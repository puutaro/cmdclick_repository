

class ShareFileMaker:
    def __init__(
         self, 
         fromTemplates,
    ) -> None:
        self._fromTemplates = fromTemplates
        self._out_dir = self._fromTemplates.out_dir
        self._template_dir = self._fromTemplates.template_dir
        self._share_dir_name = "share"
        self._share_dir_path = self._template_dir / self._share_dir_name
        
    def exec(
        self, 
        js_dir,
    ) -> str:
        share_js_path = self._write_share_js(js_dir)
        return f"{share_js_path}"

        
    def _write_share_js(self, js_dir):
        out_share_dir = js_dir / "share"
        to_directory_name_key_path = self._fromTemplates.copy(
            self._share_dir_path, out_share_dir, "toDirectoryNameKey.js")
        visibility_toggle_path = self._fromTemplates.copy(
            self._share_dir_path, out_share_dir, "mergeApp.js")
        visibility_toggle_path = self._fromTemplates.copy(
            self._share_dir_path, out_share_dir, "createSpeakerFilterApp.js")
        visibility_toggle_path = self._fromTemplates.copy(
            self._share_dir_path, out_share_dir, "visibilityToggle.js")
        layout_toolbar_rows_by_count = self._fromTemplates.copy(
            self._share_dir_path, out_share_dir, "layoutToolbarRowsByCount.js")
        open_zoom_link_path = self._fromTemplates.copy(
            self._share_dir_path, out_share_dir, "openZoomLink.js")
        return f"{visibility_toggle_path}  {layout_toolbar_rows_by_count} {open_zoom_link_path} {to_directory_name_key_path}"
