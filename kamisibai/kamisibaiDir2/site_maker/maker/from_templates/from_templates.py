
import shutil
from pathlib import Path

class FromTemplates:
    
    def __init__(
         self, 
         out_dir,
         template_dir,
    ) -> None:
        self.out_dir = out_dir
        self.template_dir = template_dir
        
    def make_dirp(self, dir_path: str | Path) -> Path:
        path = Path(dir_path)
        path.mkdir(parents=True, exist_ok=True)
        return path

    def make_contents_from_temple(self, template):
        if not template.exists():
            print(f"[!] 警告: fileが見つからないためスキップします: {template}")
            return None
        return template.read_text(encoding="utf-8")

    def make_file_from_temple(self, template, dest_path):
        content = self.make_contents_from_temple(template)
        self.make_file_from_content(content, dest_path)
    
    def make_file_from_content(self, content, dest_path):
        self.make_dirp(Path(dest_path).parent)
        dest_path.write_text(content, encoding="utf-8")
    
    def copy(self, src_dir_path, dest_dir_path, target_file) -> str:
        dest_dir_path.mkdir(parents=True, exist_ok=True)
        zoom_path = dest_dir_path / target_file
        shutil.copy2(src_dir_path / target_file, zoom_path)
        return zoom_path