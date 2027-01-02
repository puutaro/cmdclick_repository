
import shutil
from pathlib import Path

def _find_integrateData(out_dir, file_name):
    file_path = out_dir / file_name
    if file_path.is_file():
        return out_dir / file_name
    return None

def make_js_by_mv(out_dir, js_dir, js_name):
    cfg_path = _find_integrateData(out_dir, js_name)
    if cfg_path is None:
        print(f"[!] 警告: {js_name} が見つかりませんでした: {out_dir}")
        return

    js_root = Path(js_dir)
    js_root.mkdir(parents=True, exist_ok=True)
    integrate_js_path = js_root / js_name

    print(f"path: {integrate_js_path}\n")
    shutil.move(cfg_path, integrate_js_path)

def make_integrate_js(out_dir, js_dir):
    make_js_by_mv(out_dir, js_dir, "integrateData.js")


def make_integrate_level2_js(out_dir, js_dir):
    make_js_by_mv(out_dir, js_dir, "integrateDataLevel2.js")
