import html
import json
import shutil
from collections import defaultdict
from pathlib import Path
from pdata.make_pdata import make_pages_data

def _fmt_mmss(sec):
    total = max(0, int(sec))
    mm, ss = divmod(total, 60)
    return f"{mm:02d}:{ss:02d}"

def _write_search_html_js(search_dir_path, js_dir):
    search_html_template = search_dir_path / "search.html"
    search_app_js_template = search_dir_path / "searchApp.js"

    if not search_html_template.exists():
        print(f"[!] 警告: search.html が見つからないためスキップします: {search_html_template}")
        return None
    if not search_app_js_template.exists():
        print(f"[!] 警告: searchApp.js が見つからないためスキップします: {search_app_js_template}")
        return None

    search_html_text = search_html_template.read_text(encoding="utf-8")
    search_app_js_text = search_app_js_template.read_text(encoding="utf-8")

    content = (
        "// GENERATED FROM templates/search/search.html & searchApp.js - DO NOT EDIT\n"
        f"const searchHtml = {json.dumps(search_html_text, ensure_ascii=False)};\n"
        f"{search_app_js_text}\n"
    )
    search_html_and_js_path = js_dir / "search.js"
    search_html_and_js_path.write_text(content, encoding="utf-8")
    return search_html_and_js_path

def _write_search_css(search_dir_path, css_dir):
    search_css_name = "searchCss.css"
    search_css_template = search_dir_path / search_css_name

    if not search_css_template.exists():
        print(f"[!] 警告: searchCss.css が見つからないためスキップします: {search_css_template}")
        return None

    search_css_text = search_css_template.read_text(encoding="utf-8")

    content = (
        f"{search_css_text}\n"
    )
    search_css_path = css_dir / search_css_name
    search_css_path.write_text(content, encoding="utf-8")
    return search_css_template

def exec_make_html(output_folder, page_size):
    out_dir = Path(output_folder)

    # 1. config.json からタイトルを取得（存在しない場合はデフォルト名）
    info_path = out_dir / "config.json"
    display_title = "Storyboard"
    if info_path.exists():
        with open(info_path, "r", encoding="utf-8") as f:
            info_data = json.load(f)
            display_title = info_data.get("title", "Storyboard")

    print("[1/2] ページデータを構築中...")
    pages_data = make_pages_data(str(out_dir), page_size)
    if not pages_data:
        print(f"[!] エラー: 有効なカードデータが見つかりませんでした: {output_folder}")
        return

    # 2. 検索・描画用の js/data.js を構築・出力（parentDir ごとに集約）
    grouped = defaultdict(list)
    order = []

    for page_idx, chunk in enumerate(pages_data, start=1):
        for i, s, full_fn, scene_title, bg_color, scene_bg_color in chunk:
            parts = Path(str(full_fn).lstrip("/")).parts
            # full_fn が "scene_01/0000/image.webp" や "scenes/scene_01/0000/image.webp" の両方に対応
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

    js_dir = out_dir / "js"
    js_dir.mkdir(parents=True, exist_ok=True)
    data_js_path = js_dir / "data.js"
    with open(data_js_path, "w", encoding="utf-8") as f:
        f.write("const allData = ")
        json.dump(search_list, f, ensure_ascii=False, indent=2)
        f.write(";\n")

    # 3. テンプレートから index.html / js/search_html.js / html/zoom.html を出力
    print(f"[2/2] HTML出力中 (全 {len(pages_data)} ページ分を data.js に集約)...")
    template_dir = Path(__file__).resolve().parent / "templates"
    index_template = (template_dir / "index.html").read_text(encoding="utf-8")

    escaped_title = html.escape(display_title, quote=True)
    js_title = json.dumps(display_title, ensure_ascii=False)

    rendered_index = (
        index_template
        .replace("__MOVE2IMAGE_TITLE__", escaped_title)
        .replace("__MOVE2IMAGE_TITLE_JSON__", js_title)
    )

    index_path = out_dir / "index.html"
    index_path.write_text(rendered_index, encoding="utf-8")

    search_dir_name = "search"
    search_dir_path = template_dir / search_dir_name
    search_html_js_path = _write_search_html_js(search_dir_path, js_dir)
    css_dir = out_dir / "css"
    css_dir.mkdir(parents=True, exist_ok=True)
    search_css_path = _write_search_css(search_dir_path, css_dir)

    zoom_dir = out_dir / "html"
    zoom_dir.mkdir(parents=True, exist_ok=True)
    zoom_path = zoom_dir / "zoom.html"
    shutil.copy2(template_dir / "zoom.html", zoom_path)

    print(
        f"\n[+] HTMLの生成が完了しました！\n"
        f"    出力先: {index_path}\n"
        f"    ズーム: {zoom_path}\n"
        f"    データ: {data_js_path}\n"
        f"    検索UI: {search_html_js_path or '(skipped)'}\n"
        f"    検索UI CSS: {search_css_path or '(skipped)'}\n"
    )