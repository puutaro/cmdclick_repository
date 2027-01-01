from collections import Counter
import json
import os


class IntegrateDataBuilder:
    """カード集約データ（integrateData.js）を生成する"""

    def __init__(self, similarity_threshold=0.9, other_ratio_threshold=0.05):
        self.similarity_threshold = similarity_threshold
        self.other_ratio_threshold = other_ratio_threshold

    @staticmethod
    def normalize_speaker(speaker):
        """話者名を正規化する（空・欠損は UNK）"""
        if not isinstance(speaker, str):
            return "UNK"
        trimmed = speaker.strip()
        return trimmed if trimmed else "UNK"

    @staticmethod
    def parse_start_end_time(card_config):
        """card_config から startTime / endTime (MM:SS) を取得する"""
        time_str = str(card_config.get("time_str", ""))
        parts = [p.strip() for p in time_str.split("-")]
        if len(parts) == 2 and parts[0] and parts[1]:
            return parts[0], parts[1]
        return "00:00", "00:00"

    def build_scene_cards(self, card_entries):
        """1シーン分のカード配列から集約済み cards 配列を生成する"""
        if not card_entries:
            return []

        total_cards = len(card_entries)
        speaker_counts = Counter(
            self.normalize_speaker(entry.get("speaker")) for entry in card_entries
        )
        other_speakers = {
            sp
            for sp, count in speaker_counts.items()
            if (count / total_cards) <= self.other_ratio_threshold
        }

        merged_cards = []
        prev_speaker = None
        prev_is_other = False

        for entry in card_entries:
            card_id = str(entry["id"])
            raw_speaker = self.normalize_speaker(entry.get("speaker"))
            is_other = raw_speaker in other_speakers
            output_speaker = "other" if is_other else raw_speaker

            start_time = entry["start_time"]
            end_time = entry["end_time"]
            sim_raw = entry.get("before_similarity")
            sim = None
            if sim_raw is not None and not isinstance(sim_raw, bool):
                try:
                    sim = float(sim_raw)
                except (TypeError, ValueError):
                    sim = None

            can_merge = (
                len(merged_cards) > 0
                and not is_other
                and not prev_is_other
                and sim is not None
                and sim >= self.similarity_threshold
                and prev_speaker == output_speaker
            )

            if can_merge:
                prev = merged_cards[-1]
                prev["text"].append(card_id)
                prev["endTime"] = end_time
            else:
                merged_cards.append(
                    {
                        "inteId": f"{len(merged_cards):06d}",
                        "startTime": start_time,
                        "endTime": end_time,
                        "speaker": output_speaker,
                        "text": [card_id],
                    }
                )

            prev_speaker = output_speaker
            prev_is_other = is_other

        return merged_cards

    def write_integrate_data_js(self, output_folder, scenes_data):
        """output_folder/integrateData.js を出力する"""
        all_data = []
        for scene in scenes_data:
            parent_dir = scene["parentDir"]
            card_entries = scene["cards"]
            all_data.append(
                {
                    "parentDir": parent_dir,
                    "cards": self.build_scene_cards(card_entries),
                }
            )

        out_path = os.path.join(output_folder, "integrateData.js")
        json_text = json.dumps(all_data, ensure_ascii=False, indent=2)
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(f"const integrateAllData = {json_text};\n")
        return out_path