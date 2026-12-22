import os
import json
import math
from html_builder.pdata.make_pdata_5min import make_pages_data
from .save_html_page import save_html_page

def build_html():
    import argparse
    parser = argparse.ArgumentParser(description="カードデータからHTMLを生成します")
    parser.add_argument('--out', type=str, required=True, help='カードフォルダやinfo.jsonがある出力フォルダのパス')
    args = parser.parse_args()

    output_folder = args.out

    # 1. info.json からタイトルを取得（存在しない場合はデフォルト名）
    info_path = os.path.join(output_folder, "info.json")
    display_title = "Storyboard"
    if os.path.exists(info_path):
        with open(info_path, "r", encoding="utf-8") as f:
            info_data = json.load(f)
            display_title = info_data.get("title", "Storyboard")

    print("[1/2] ページデータを構築中...")
    # make_pages_data を使ってデータを取得（自動で画像も img/ に配置されます）[cite: 7]
    pages_data = make_pages_data(output_folder)
    if not pages_data:
        print(f"[!] エラー: 有効なカードデータが見つかりませんでした: {output_folder}")
        return

    # 2. 検索機能用の data.js を構築・出力
    search_list = []
    for chunk in pages_data:
        for i, s, full_fn in chunk:
            sm, ss = divmod(int(s.start), 60)
            search_list.append({
                "id": f"{i:04d}",
                "page": math.floor(s.start / 300) + 1,
                "time": f"{sm:02d}:{ss:02d}",
                "text": s.text.strip(),
                "img": f"scene/{full_fn}"
            })

    data_js_path = os.path.join(output_folder, "data.js")
    with open(data_js_path, "w", encoding="utf-8") as f:
        f.write("const allData = ")
        json.dump(search_list, f, ensure_ascii=False)
        f.write(";")

    # 3. save_html_page を使って各ページとズーム画面を出力[cite: 8]
    total_pages = len(pages_data)
    print(f"[2/2] HTML出力中 (全 {total_pages} ページ)...")
    for idx, chunk in enumerate(pages_data):
        page_idx = idx + 1
        save_html_page(page_idx, total_pages, chunk, output_folder, display_title)[cite: 8]
        print(f"      出力進捗: {page_idx:4} / {total_pages} ページ")

    print(f"\n[+] HTMLの生成が完了しました！\n    出力先: {os.path.join(output_folder, 'index.html')}")

if __name__ == "__main__":
    main()