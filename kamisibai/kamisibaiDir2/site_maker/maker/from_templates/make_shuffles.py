
import json

class ShuffleFileMaker:
    def __init__(
         self, 
         fromTemplates,
    ) -> None:
        self._fromTemplates = fromTemplates
        self._out_dir = self._fromTemplates.out_dir
        self._template_dir = self._fromTemplates.template_dir
        self._shuffle_dir_name = "shuffle"
        self._shuffle_dir_path = self._template_dir / self._shuffle_dir_name
        
    def exec(
        self, 
        js_dir,
    ) -> str:
        shuffle_html_js_path = self._write_shuffle_html_js(self._shuffle_dir_path, js_dir)
        shuffle_css_path = self._write_shuffle_css(self._shuffle_dir_path)
        return f"{shuffle_html_js_path}, {shuffle_css_path}"

        
        
    def _write_shuffle_html_js(self, shuffle_dir_path, js_dir):
        shuffle_html_template = shuffle_dir_path / "shuffle.html"
        shuffle_html_text = self._fromTemplates.make_contents_from_temple(
            shuffle_html_template)
        shuffle_app_js_template = shuffle_dir_path / "shuffleApp.js"
        shuffle_app_js_text = self._fromTemplates.make_contents_from_temple(
            shuffle_app_js_template)

        content = (
            f"const shuffleHtml = {json.dumps(shuffle_html_text, ensure_ascii=False)};\n"
            f"{shuffle_app_js_text}\n"
        )
        shuffle_html_and_js_path = js_dir / self._shuffle_dir_name / "shuffle.js"
        self._fromTemplates.make_file_from_content(
            content, shuffle_html_and_js_path)
        return shuffle_html_and_js_path

    def _write_shuffle_css(self, shuffle_dir_path):
        css_dir = self._out_dir / "css"
        css_dir.mkdir(parents=True, exist_ok=True)
        shuffle_css_name = "shuffleCss.css"
        shuffle_css_template = shuffle_dir_path / shuffle_css_name
        self._fromTemplates.make_file_from_temple(
           shuffle_css_template,
            css_dir / shuffle_css_name,
        )
        return shuffle_css_template
