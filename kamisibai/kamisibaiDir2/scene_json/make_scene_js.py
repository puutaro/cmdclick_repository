import argparse
import json
from pathlib import Path


def count_numbered_dirs(scene_dir: Path) -> int:
    """シーンフォルダ直下の連番（数字のみ）ディレクトリ数を数える"""
    return sum(
        1
        for entry in scene_dir.iterdir()
        if entry.is_dir() and entry.name.isdigit()
    )


def build_scenes_json(root_dir: Path) -> dict:
    scenes_root = root_dir / "scenes"
    scenes = []

    if scenes_root.is_dir():
        for scene_dir in sorted(scenes_root.iterdir(), key=lambda p: p.name):
            if not scene_dir.is_dir():
                continue
            scenes.append({
                "name": scene_dir.name,
                "num": count_numbered_dirs(scene_dir),
            })

    return {"scenes": scenes}


def main() -> None:
    parser = argparse.ArgumentParser(
        description="scenes/ 配下の連番ディレクトリ数を集計して scene.js を出力します。"
    )
    parser.add_argument(
        "--out-dir",
        type=Path,
        required=True,
        help="scenes/ フォルダがあるルートディレクトリ",
    )
    args = parser.parse_args()

    out_dir_path = args.out_dir
    data = build_scenes_json(out_dir_path)
    json_text = json.dumps(data, indent=2, ensure_ascii=False)

    scenes_dir = out_dir_path / "scenes"
    scenes_dir.mkdir(parents=True, exist_ok=True)
    scene_js_path = scenes_dir / "scene.js"

    scene_js_path.write_text(f"window.SCENE_DATA = {json_text};\n", encoding="utf-8")


if __name__ == "__main__":
    main()