
import shutil
from pathlib import Path

def _find_integrateData(out_dir, file_name):
    """config.json のパスを解決する（なければ None）"""
    if out_dir.exists():
        return out_dir / file_name 
    return None


def make_integrate_js(out_dir, js_dir):
    integrateDataJsName = "integrateData.js"
    cfg_path = _find_integrateData(out_dir, integrateDataJsName)
    if cfg_path is None:
        print(f"[!] 警告: {integrateDataJsName} が見つかりませんでした: {out_dir}")
        return

    js_root = Path(js_dir)
    js_root.mkdir(parents=True, exist_ok=True)
    integrate_js_path = js_root / integrateDataJsName

    print(f"integrate_js_path: {integrate_js_path}\n")
    shutil.move(cfg_path, integrate_js_path)

