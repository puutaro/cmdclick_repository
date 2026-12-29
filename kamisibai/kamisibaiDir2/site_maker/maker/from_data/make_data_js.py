import os
import json
from pathlib import Path

from collections import defaultdict

class Segment:
    """Whisperのセグメントの代わりとなるデータ保持用クラス"""
    def __init__(self, start, end, text, bg_color="#ffffff"):
        self.start = start
        self.end = end
        self.text = text
        self.bg_color = bg_color

def _make_pages_data(output_folder, p_size):
    """
    保存されたシーン・カードフォルダ群からデータを読み込み、
    シーンごとに独立させつつ page_size枚ごとにチャンク分割した pages_data を構築して返す関数。
    ※ 必要な画像は自動的に img/ フォルダへ配置されます。
    """
    scenes_root = os.path.join(output_folder, "scenes")

    if not os.path.exists(scenes_root):
        return []

    # 1. ルートの config.json から全体の背景色を取得
    config_path = os.path.join(output_folder, "config.json")
    config_bg_color = "#ffffff"
    if os.path.exists(config_path):
        try:
            with open(config_path, "r", encoding="utf-8") as f:
                config_data = json.load(f)
                config_bg_color = config_data.get("background_color", "#ffffff")
        except Exception:
            pass

    pages_data = []

    # 2. scenes/ 配下のシーンフォルダを昇順で取得
    scene_dirs = sorted(os.listdir(scenes_root))
    for scene_dir_name in scene_dirs:
        scene_dir = os.path.join(scenes_root, scene_dir_name)
        if not os.path.isdir(scene_dir):
            continue

        # 3. scene_config.json からシーンタイトルと背景色を取得
        scene_config_path = os.path.join(scene_dir, "scene_config.json")
        scene_title = scene_dir_name
        scene_bg_color = "#ffffff"
        if os.path.exists(scene_config_path):
            try:
                with open(scene_config_path, "r", encoding="utf-8") as f:
                    scene_config = json.load(f)
                    scene_title = scene_config.get("title", scene_dir_name)
                    scene_bg_color = scene_config.get("background_color", "#ffffff")
            except Exception:
                pass

        # このシーン専用のデータリスト（シーンが変わるたびにリセットされる）
        scene_processed_data = []

        # 4. シーン内のカードフォルダ（0000, 0001 など）を昇順で取得
        card_dirs = sorted(os.listdir(scene_dir))
        for card_id_str in card_dirs:
            card_dir = os.path.join(scene_dir, card_id_str)
            if not os.path.isdir(card_dir):
                continue

            card_config_path = os.path.join(card_dir, "card_config.json")
            text_path = os.path.join(card_dir, "text.txt")
            src_rel_img_path = os.path.join(scene_dir_name, card_id_str, "image.webp")

            if not os.path.exists(card_config_path) or not os.path.exists(text_path):
                continue

            # card_config.json から時間情報とカード背景色を読み込み
            with open(card_config_path, "r", encoding="utf-8") as f:
                card_config = json.load(f)

            # text.txt からセリフを読み込み
            with open(text_path, "r", encoding="utf-8") as f:
                text = f.read()

            start = card_config.get("start", 0.0)
            end = card_config.get("end", 0.0)
            card_bg_color = card_config.get("background_color", "#ffffff")

            # Segment オブジェクトの作成
            s = Segment(start, end, text, bg_color=card_bg_color)

            # シーン専用リストに追加
            scene_processed_data.append((int(card_id_str), s, src_rel_img_path, scene_title, config_bg_color, scene_bg_color))
        
        # シーン単位で p_size ごとにチャンク分割し、pages_data に追加
        # これにより、シーンの境界で必ず新しいページ（インデックス）からスタートするようになります
        for i in range(0, len(scene_processed_data), p_size):
            chunk = scene_processed_data[i:i + p_size]
            if chunk:
                pages_data.append(chunk)

    return pages_data

def _fmt_mmss(sec):
    total = max(0, int(sec))
    mm, ss = divmod(total, 60)
    return f"{mm:02d}:{ss:02d}"

def make_data_js(out_dir, output_folder, page_size, js_dir):
    pages_data = _make_pages_data(str(out_dir), page_size)
    if not pages_data:
        print(f"[!] エラー: 有効なカードデータが見つかりませんでした: {output_folder}")
        return

    # 2. 検索・描画用の js/data.js を構築・出力（parentDir ごとに集約）
    grouped = defaultdict(list)
    order = []

    for page_idx, chunk in enumerate(pages_data, start=1):
        for i, s, full_fn, scene_title, bg_color, scene_bg_color in chunk:
            parts = Path(str(full_fn).lstrip("/")).parts
            # full_fn html_maker/maker/exec_make_html.pyが "scene_01/0000/image.webp" や "scenes/scene_01/0000/image.webp" の両方に対応
            if parts and parts[0] == "scenes":
                parts = parts[1:]
            parent_dir = parts[0] if parts else "scene_01"

            if parent_dir not in grouped:
                order.append(parent_dir)

            sm, ss = divmod(int(s.start), 60)
            grouped[parent_dir].append({
                "id": f"{i:06d}",
                "page": page_idx,
                "startTime": _fmt_mmss(s.start),
                "endTime": _fmt_mmss(s.end),
                "text": s.text.strip(),
            })

    search_list = [
        {"parentDir": p, "cards": grouped[p]}
        for p in order
    ]

    data_js_path = js_dir / "data.js"
    with open(data_js_path, "w", encoding="utf-8") as f:
        f.write("const allData = ")
        json.dump(search_list, f, ensure_ascii=False, indent=2)
        f.write(";\n")
