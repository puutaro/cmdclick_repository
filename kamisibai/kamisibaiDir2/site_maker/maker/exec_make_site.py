import html
import json
from pathlib import Path
from maker.from_templates.from_templates import FromTemplates
from maker.from_templates.make_searchs import SearchFileMaker
from maker.from_templates.make_shuffles import ShuffleFileMaker
from maker.from_data.make_data_js import make_data_js
from maker.from_data.make_config_js import make_config_js

def make_html(display_title, template_dir, out_dir):
    escaped_title = html.escape(display_title, quote=True)
    js_title = json.dumps(display_title, ensure_ascii=False)

    index_template = (template_dir / "index.html").read_text(encoding="utf-8")
    rendered_index = (
        index_template
        .replace("__MOVE2IMAGE_TITLE__", escaped_title)
        .replace("__MOVE2IMAGE_TITLE_JSON__", js_title)
    )

    index_path = out_dir / "index.html"
    index_path.write_text(rendered_index, encoding="utf-8")


def make_addon(template_dir, out_dir, js_dir):
    fromTemplates = FromTemplates(out_dir, template_dir)
    searchMaker = SearchFileMaker(fromTemplates)
    search_paths = searchMaker.exec(js_dir)
    shuffleMaker = ShuffleFileMaker(fromTemplates)
    shuffle_paths = shuffleMaker.exec(js_dir)

    zoom_dir = out_dir / "html"
    zoom_path = fromTemplates.copy(template_dir, zoom_dir, "zoom.html")
    img_scale_js_path = fromTemplates.copy(template_dir / "imgScale", js_dir, "imgScale.js")
    txt_scale_js_path = fromTemplates.copy(template_dir / "txtScale", js_dir, "txtScale.js")
    print(
        f"    ズーム: {zoom_path}\n"
        f"    検索: {search_paths or '(skipped)'}\n"
        f"    shuffle: {shuffle_paths or '(skipped)'}\n"
        f"    imgScale: {img_scale_js_path or '(skipped)'}\n"
        f"    txtScale: {txt_scale_js_path or '(skipped)'}\n"
    )

def exec_make_site(output_folder, page_size):
    print("[1/2] ページデータを構築中...")
    out_dir = Path(output_folder)
    js_dir = out_dir / "js"
    js_dir.mkdir(parents=True, exist_ok=True)
    # 1. config.json からタイトルを取得（存在しない場合はデフォルト名）
    info_path = out_dir / "config.json"
    display_title = "Storyboard"
    if info_path.exists():
        with open(info_path, "r", encoding="utf-8") as f:
            info_data = json.load(f)
            display_title = info_data.get("title", "Storyboard")

    print("[1/2] making data js...")
    make_data_js(out_dir, output_folder, page_size, js_dir)
    print("[1/2] making config js...")
    make_config_js(out_dir, output_folder, js_dir)
    print("[1/2] making html...")
    template_dir = Path(__file__).resolve().parent / "templates"
    make_html(display_title, template_dir, out_dir)
    print("[1/2] making addon...")
    make_addon(template_dir, out_dir, js_dir)