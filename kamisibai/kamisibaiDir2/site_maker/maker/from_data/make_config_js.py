
import json
from pathlib import Path

EXCLUDED_CONFIG_KEYS = {
    "language",
    "model",
    "vad_filter",
    "total_segments",
    "conflict_term_count",
    "conflict_rule",
}

def _find_config_json(out_dir):
    """config.json のパスを解決する（なければ None）"""
    if out_dir.exists():
        return out_dir / "config.json"
    return None


def make_config_js(out_dir, output_folder, js_dir):
    """config.json から不要キーを除外して js/config.js を出力する"""
    cfg_path = _find_config_json(out_dir)
    if cfg_path is None:
        print(f"[!] 警告: config.json が見つかりませんでした: {output_folder}")
        return

    with open(cfg_path, "r", encoding="utf-8") as f:
        config_data = json.load(f)

    filtered_config = {
        k: v for k, v in config_data.items() if k not in EXCLUDED_CONFIG_KEYS
    }

    js_root = Path(js_dir)
    js_root.mkdir(parents=True, exist_ok=True)
    config_js_path = js_root / "config.js"

    print(f"config_js_path: {config_js_path}\n")
    with open(config_js_path, "w", encoding="utf-8") as f:
        f.write("const configData = ")
        json.dump(filtered_config, f, ensure_ascii=False, indent=2)
        f.write(";\n")

