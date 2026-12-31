import os
import json
from pathlib import Path

from collections import defaultdict

class Segment:
    """Whisperのセグメントの代わりとなるデータ保持用クラス"""
    def __init__(self, start, end, text, bg_color="#ffffff", speaker="UNK", before_similarity=None):
        self.start = start
        self.end = end
        self.text = text
        self.bg_color = bg_color
        self.speaker = speaker
        self.before_similarity = before_similarity

def _load_valid_speakers(out_dir):
    """config.json から speakers 一覧を取得する（なければ空集合）"""
    try:
        with open(out_dir, "r", encoding="utf-8") as f:
            data = json.load(f)
        speakers = data.get("speakers")
        if isinstance(speakers, list):
            return {str(s) for s in speakers if isinstance(s, str) and s}
    except Exception:
        pass
    return set()

def _normalize_speaker(raw_speaker, valid_speakers):
    if not isinstance(raw_speaker, str):
        return "UNK"
    speaker = raw_speaker.strip()
    if not speaker:
        return "UNK"
    if valid_speakers and speaker not in valid_speakers and speaker != "UNK":
        return "UNK"
    return speaker

def _normalize_before_similarity(raw_value):
    if isinstance(raw_value, bool) or raw_value is None:
        return None
    if isinstance(raw_value, (int, float)):
        return float(raw_value)
    return None

def _make_pages_data(output_folder, p_size):
    scenes_root = os.path.join(output_folder, "scenes")
    if not os.path.exists(scenes_root):
        return []

    config_path = os.path.join(output_folder, "config.json")
    config_bg_color = "#ffffff"
    if os.path.exists(config_path):
        try:
            with open(config_path, "r", encoding="utf-8") as f:
                config_data = json.load(f)
                config_bg_color = config_data.get("background_color", "#ffffff")
        except Exception:
            pass

    pages_data = []

    for scene_dir_name in sorted(os.listdir(scenes_root)):
        scene_dir = os.path.join(scenes_root, scene_dir_name)
        if not os.path.isdir(scene_dir):
            continue

        scene_config_path = os.path.join(scene_dir, "scene_config.json")
        scene_title = scene_dir_name
        scene_bg_color = "#ffffff"
        if os.path.exists(scene_config_path):
            try:
                with open(scene_config_path, "r", encoding="utf-8") as f:
                    scene_config = json.load(f)
                    scene_title = scene_config.get("title", scene_dir_name)
                    scene_bg_color = scene_config.get("background_color", "#ffffff")
            except Exception:
                pass

        scene_processed_data = []

        for card_id_str in sorted(os.listdir(scene_dir)):
            card_dir = os.path.join(scene_dir, card_id_str)
            if not os.path.isdir(card_dir):
                continue

            card_config_path = os.path.join(card_dir, "card_config.json")
            text_path = os.path.join(card_dir, "text.txt")
            src_rel_img_path = os.path.join(scene_dir_name, card_id_str, "image.webp")

            if not os.path.exists(card_config_path) or not os.path.exists(text_path):
                continue

            with open(card_config_path, "r", encoding="utf-8") as f:
                card_config = json.load(f)

            with open(text_path, "r", encoding="utf-8") as f:
                text = f.read()

            start = card_config.get("start", 0.0)
            end = card_config.get("end", 0.0)
            card_bg_color = card_config.get("background_color", "#ffffff")
            speaker = str(card_config.get("speaker") or "UNK").strip() or "UNK"
            before_similarity = _normalize_before_similarity(card_config.get("before_similarity"))

            s = Segment(
                start,
                end,
                text,
                bg_color=card_bg_color,
                speaker=speaker,
                before_similarity=before_similarity,
            )
            scene_processed_data.append((
                int(card_id_str),
                s,
                src_rel_img_path,
                scene_title,
                config_bg_color,
                scene_bg_color,
                speaker,
                before_similarity,
            ))

        for i in range(0, len(scene_processed_data), p_size):
            chunk = scene_processed_data[i:i + p_size]
            if chunk:
                pages_data.append(chunk)

    return pages_data

def _fmt_mmss(sec):
    total = max(0, int(sec))
    mm, ss = divmod(total, 60)
    return f"{mm:02d}:{ss:02d}"

def make_data_js(out_dir, output_folder, page_size, js_dir):
    pages_data = _make_pages_data(str(out_dir), page_size)
    if not pages_data:
        print(f"[!] エラー: 有効なカードデータが見つかりませんでした: {output_folder}")
        return

    valid_speakers = _load_valid_speakers(out_dir)

    # 2. 検索・描画用の js/data.js を構築・出力（parentDir ごとに集約）
    grouped = defaultdict(list)
    order = []

    for page_idx, chunk in enumerate(pages_data, start=1):
        for card_entry in chunk:
            i, s, full_fn, scene_title, bg_color, scene_bg_color = card_entry[:6]
            raw_speaker = card_entry[6] if len(card_entry) > 6 else getattr(s, "speaker", "UNK")
            before_similarity = (
                card_entry[7]
                if len(card_entry) > 7
                else _normalize_before_similarity(getattr(s, "before_similarity", None))
            )
            speaker = _normalize_speaker(raw_speaker, valid_speakers)

            parts = Path(str(full_fn).lstrip("/")).parts
            if parts and parts[0] == "scenes":
                parts = parts[1:]
            parent_dir = parts[0] if parts else "scene_01"

            if parent_dir not in grouped:
                order.append(parent_dir)

            grouped[parent_dir].append({
                "id": f"{i:06d}",
                "page": page_idx,
                "startTime": _fmt_mmss(s.start),
                "endTime": _fmt_mmss(s.end),
                "speaker": speaker,
                "before_similarity": before_similarity,
                "text": s.text.strip(),
            })

    search_list = [
        {"parentDir": p, "cards": grouped[p]}
        for p in order
    ]

    data_js_path = Path(js_dir) / "data.js"
    print(f"data_js_path: {data_js_path}\n")
    with open(data_js_path, "w", encoding="utf-8") as f:
        f.write("const allData = ")
        json.dump(search_list, f, ensure_ascii=False, indent=2)
        f.write(";\n")
