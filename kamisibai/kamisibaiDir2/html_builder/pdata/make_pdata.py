import os
import json
import math

class Segment:
    """Whisperのセグメントの代わりとなるデータ保持用クラス"""
    def __init__(self, start, end, text, bg_color="#ffffff"):
        self.start = start
        self.end = end
        self.text = text
        self.bg_color = bg_color

def make_pages_data(output_folder, p_size):
    """
    保存されたシーン・カードフォルダ群からデータを読み込み、
    シーンごとに独立させつつ page_size枚ごとにチャンク分割した pages_data を構築して返す関数。
    ※ 必要な画像は自動的に img/ フォルダへ配置されます。
    """
    scenes_root = os.path.join(output_folder, "scenes")
    # img_output_dir = os.path.join(output_folder, "img")
    # os.makedirs(img_output_dir, exist_ok=True)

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
    global_idx = 0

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
            # src_img_path = os.path.join(card_dir, "image.webp")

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

            # 画像ファイルを img/ フォルダへ配置
            # full_fn = f"full_{global_idx:04d}.webp"
            # dest_img_path = os.path.join(img_output_dir, full_fn)
            # if os.path.exists(src_img_path) and not os.path.exists(dest_img_path):
            #     with open(src_img_path, "rb") as f_src, open(dest_img_path, "wb") as f_dst:
            #         f_dst.write(f_src.read())

            # シーン専用リストに追加
            scene_processed_data.append((global_idx, s, src_rel_img_path, scene_title, config_bg_color, scene_bg_color))
            global_idx += 1
        
        # シーン単位で p_size ごとにチャンク分割し、pages_data に追加
        # これにより、シーンの境界で必ず新しいページ（インデックス）からスタートするようになります
        for i in range(0, len(scene_processed_data), p_size):
            chunk = scene_processed_data[i:i + p_size]
            if chunk:
                pages_data.append(chunk)

    return pages_data