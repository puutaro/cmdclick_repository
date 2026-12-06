import os
import json
import math

class Segment:
    """Whisperのセグメントの代わりとなるデータ保持用クラス"""
    def __init__(self, start, end, text):
        self.start = start
        self.end = end
        self.text = text

def make_pages_data(output_folder):
    """
    保存されたカードフォルダ群からデータを読み込み、
    save_html_page 関数がそのまま受け取れる形式の pages_data を構築して返す関数。
    ※ 必要な画像は自動的に img/ フォルダへ配置されます。
    """
    cards_root = os.path.join(output_folder, "cards")
    img_output_dir = os.path.join(output_folder, "img")
    os.makedirs(img_output_dir, exist_ok=True)

    if not os.path.exists(cards_root):
        return []

    processed_data = []
    # cards/ 配下のフォルダ名（0000, 0001 など）を昇順で取得
    card_dirs = sorted(os.listdir(cards_root))

    for card_id_str in card_dirs:
        card_dir = os.path.join(cards_root, card_id_str)
        if not os.path.isdir(card_dir):
            continue

        meta_path = os.path.join(card_dir, "meta.json")
        text_path = os.path.join(card_dir, "text.txt")
        src_img_path = os.path.join(card_dir, "image.webp")

        if not os.path.exists(meta_path) or not os.path.exists(text_path):
            continue

        # 1. meta.json から時間情報を読み込み
        with open(meta_path, "r", encoding="utf-8") as f:
            meta = json.load(f)

        # 2. text.txt からセリフを読み込み
        with open(text_path, "r", encoding="utf-8") as f:
            text = f.read()

        i = int(card_id_str)
        start = meta.get("start", 0.0)
        end = meta.get("end", 0.0)

        # 3. セグメントオブジェクトの作成
        s = Segment(start, end, text)

        # 4. save_html_page が期待する形式 (full_0000.webp) に合わせるため、画像を img/ フォルダに配置
        full_fn = f"full_{i:04d}.webp"
        dest_img_path = os.path.join(img_output_dir, full_fn)
        if os.path.exists(src_img_path) and not os.path.exists(dest_img_path):
            with open(src_img_path, "rb") as f_src, open(dest_img_path, "wb") as f_dst:
                f_dst.write(f_src.read())

        # save_html_page が受け取る (index, segment_obj, filename) のタプル形式で追加
        processed_data.append((i, s, full_fn))

    # 300秒（5分）ごとにチャンク分割して pages_data を作成
    pages_data = []
    if processed_data:
        max_s = processed_data[-1][1].start
        total_p = math.ceil(max_s / 300) if max_s > 0 else 1
        for p in range(1, total_p + 1):
            chunk = [d for d in processed_data if (p-1)*300 <= d[1].start < p*300]
            if chunk:
                pages_data.append(chunk)

    return pages_data