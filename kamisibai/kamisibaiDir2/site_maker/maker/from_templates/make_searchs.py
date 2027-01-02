
import json

class SearchFileMaker:
    def __init__(
         self, 
         fromTemplates,
    ) -> None:
        self._fromTemplates = fromTemplates
        self._out_dir = self._fromTemplates.out_dir
        self._template_dir = self._fromTemplates.template_dir
        self._search_dir_name = "search"
        self._search_dir_path = self._template_dir / self._search_dir_name
        
    def exec(
        self, 
        js_dir,
    ) -> str:
        search_html_js_path = self._write_search_html_js(self._search_dir_path, js_dir)
        search_css_path = self._write_search_css(self._search_dir_path)
        return f"{search_html_js_path}, {search_css_path}"

        
        
    def _write_search_html_js(self, search_dir_path, js_dir):
        search_html_template = search_dir_path / "search.html"
        search_html_text = self._fromTemplates.make_contents_from_temple(
            search_html_template)
        search_app_js_template = search_dir_path / "searchApp.js"
        search_app_js_text = self._fromTemplates.make_contents_from_temple(
            search_app_js_template)

        content = (
            "// GENERATED FROM templates/search/search.html & searchApp.js - DO NOT EDIT\n"
            f"const searchHtml = {json.dumps(search_html_text, ensure_ascii=False)};\n"
            f"{search_app_js_text}\n"
        )
        search_html_and_js_path = js_dir / self._search_dir_name / "search.js"
        self._fromTemplates.make_file_from_content(
            content, search_html_and_js_path)
        return search_html_and_js_path

    def _write_search_css(self, search_dir_path):
        css_dir = self._out_dir / "css"
        css_dir.mkdir(parents=True, exist_ok=True)
        search_css_name = "searchCss.css"
        search_css_template = search_dir_path / search_css_name
        self._fromTemplates.make_file_from_temple(
           search_css_template,
            css_dir / search_css_name,
        )
        return search_css_template
