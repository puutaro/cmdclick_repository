

class FmtCardTextMaker:
    def __init__(
         self, 
         fromTemplates,
    ) -> None:
        self._fromTemplates = fromTemplates
        self._out_dir = self._fromTemplates.out_dir
        self._template_dir = self._fromTemplates.template_dir
        self._fmt_card_txt_dir_name = "format"
        self._fmt_card_txt_dir_path = self._template_dir / self._fmt_card_txt_dir_name
        
    def exec(
        self, 
        js_dir,
    ) -> str:
        fmt_card_txt_js_path = self._write_src_inspect_js(self._fmt_card_txt_dir_path, js_dir)
        fmt_card_txt_css_path = self._write_src_inspect_css(self._fmt_card_txt_dir_path)
        return f"{fmt_card_txt_js_path}, {fmt_card_txt_css_path}"

        
        
    def _write_src_inspect_js(self, src_inspect_dir_path, js_dir):
        fmt_card_txt_app_js_name = "formatCardText.js"
        fmt_card_txt_app_js_template = src_inspect_dir_path / fmt_card_txt_app_js_name
        fmt_card_txt_js_text = self._fromTemplates.make_contents_from_temple(
            fmt_card_txt_app_js_template)
        fmt_card_txt_js_path = js_dir / self._fmt_card_txt_dir_name / fmt_card_txt_app_js_name
        self._fromTemplates.make_file_from_content(
            fmt_card_txt_js_text, fmt_card_txt_js_path)
        return fmt_card_txt_js_path

    def _write_src_inspect_css(self, src_inspect_dir_path):
        css_dir = self._out_dir / "css"
        css_dir.mkdir(parents=True, exist_ok=True)
        fmt_card_txt_css_name = "formatCardTextCss.css"
        fmt_card_txt_css_template = src_inspect_dir_path / fmt_card_txt_css_name
        self._fromTemplates.make_file_from_temple(
           fmt_card_txt_css_template,
            css_dir / fmt_card_txt_css_name,
        )
        return fmt_card_txt_css_template
