import shutil
from pathlib import Path
from maker.from_templates.from_templates import FromTemplates
from maker.from_templates.make_searchs import SearchFileMaker
from maker.from_templates.make_shuffles import ShuffleFileMaker
from maker.from_templates.make_src_inspect import SrcInspectFileMaker
from maker.from_templates.make_shares import ShareFileMaker
from maker.from_templates.make_format_card_text import FmtCardTextMaker
from maker.from_data.make_data_js import make_data_js
from maker.from_data.make_config_js import make_config_js
from maker.from_data.make_integrate_js import make_integrate_js, make_integrate_level2_js

def make_html(template_dir, out_dir):
    index_html_name = "index.html"
    shutil.copy2(template_dir / index_html_name, out_dir / index_html_name)

def make_addon(template_dir, out_dir, js_dir):
    fromTemplates = FromTemplates(out_dir, template_dir)
    shareMaker = ShareFileMaker(fromTemplates)
    share_paths = shareMaker.exec(js_dir)
    searchMaker = SearchFileMaker(fromTemplates)
    search_paths = searchMaker.exec(js_dir)
    shuffleMaker = ShuffleFileMaker(fromTemplates)
    shuffle_paths = shuffleMaker.exec(js_dir)
    srcInspectFileMaker = SrcInspectFileMaker(fromTemplates)
    src_inspect_paths = srcInspectFileMaker.exec(js_dir)
    fmtCardTextMaker = FmtCardTextMaker(fromTemplates)
    fmt_paths = fmtCardTextMaker.exec(js_dir)

    html_dir = out_dir / "html"
    zoom_path = fromTemplates.copy(template_dir, html_dir, "zoom.html")
    img_scale_js_path = fromTemplates.copy(template_dir / "imgScale", js_dir / "imgScale", "imgScale.js")
    txt_scale_js_path = fromTemplates.copy(template_dir / "txtScale", js_dir / "txtScale", "txtScale.js")
    print(
        f"    ズーム: {zoom_path}\n"
        f"    検索: {share_paths or '(skipped)'}\n"
        f"    検索: {search_paths or '(skipped)'}\n"
        f"    shuffle: {shuffle_paths or '(skipped)'}\n"
        f"    srcInspect: {src_inspect_paths or '(skipped)'}\n"
        f"    fmtCardText: {fmt_paths or '(skipped)'}\n"
        f"    imgScale: {img_scale_js_path or '(skipped)'}\n"
        f"    txtScale: {txt_scale_js_path or '(skipped)'}\n"
    )

def exec_make_site(output_folder, page_size):
    print("[1/2] ページデータを構築中...")
    out_dir = Path(output_folder)
    js_dir = out_dir / "js"
    js_dir.mkdir(parents=True, exist_ok=True)

    print("[1/2] making data js...")
    make_data_js(out_dir, output_folder, page_size, js_dir)
    print("[1/2] making config js...")
    make_config_js(out_dir, output_folder, js_dir)
    print("[1/2] making integragte js...")
    make_integrate_js(out_dir, js_dir)
    print("[1/2] making integragte level2 js...")
    make_integrate_level2_js(out_dir, js_dir)
    print("[1/2] making html...")
    template_dir = Path(__file__).resolve().parent / "templates"
    make_html(template_dir, out_dir)
    print("[1/2] making addon...")
    make_addon(template_dir, out_dir, js_dir)