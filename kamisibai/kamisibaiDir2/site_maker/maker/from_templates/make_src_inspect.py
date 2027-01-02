

class SrcInspectFileMaker:
    def __init__(
         self, 
         fromTemplates,
    ) -> None:
        self._fromTemplates = fromTemplates
        self._out_dir = self._fromTemplates.out_dir
        self._template_dir = self._fromTemplates.template_dir
        self._src_inspect_dir_name = "srcInspect"
        self._src_inspect_dir_path = self._template_dir / self._src_inspect_dir_name
        
    def exec(
        self, 
        js_dir,
    ) -> str:
        src_inspect_js_path = self._write_src_inspect_js(self._src_inspect_dir_path, js_dir)
        src_inspect_css_path = self._write_src_inspect_css(self._src_inspect_dir_path)
        return f"{src_inspect_js_path}, {src_inspect_css_path}"

        
        
    def _write_src_inspect_js(self, src_inspect_dir_path, js_dir):
        src_inspect_app_js_name = "srcInspectApp.js"
        src_inspect_app_js_template = src_inspect_dir_path / src_inspect_app_js_name
        src_inspect_app_js_text = self._fromTemplates.make_contents_from_temple(
            src_inspect_app_js_template)
        shuffle_html_and_js_path = js_dir / self._src_inspect_dir_name / src_inspect_app_js_name
        self._fromTemplates.make_file_from_content(
            src_inspect_app_js_text, shuffle_html_and_js_path)
        return shuffle_html_and_js_path

    def _write_src_inspect_css(self, src_inspect_dir_path):
        css_dir = self._out_dir / "css"
        css_dir.mkdir(parents=True, exist_ok=True)
        src_inspect_css_name = "srcInspectCss.css"
        src_inspect_css_template = src_inspect_dir_path / src_inspect_css_name
        self._fromTemplates.make_file_from_temple(
           src_inspect_css_template,
            css_dir / src_inspect_css_name,
        )
        return src_inspect_css_template
