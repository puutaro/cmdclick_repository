from collections import Counter
import json
import os
import re
import urllib.error
import urllib.request

try:
    import ollama as ollama_client
except ImportError:
    ollama_client = None


class IntegrateDataBuilder:
    """カード集約データ（integrateData.js）と要約を生成する"""

    def __init__(
        self,
        similarity_threshold=0.9,
        other_ratio_threshold=0.05,
        summary_char_threshold=100,
        ollama_model="qwen2.5:14b",
        ollama_host="http://localhost:11434",
        enable_summary=True,
    ):
        self.similarity_threshold = similarity_threshold
        self.other_ratio_threshold = other_ratio_threshold
        self.summary_char_threshold = summary_char_threshold
        self.ollama_model = ollama_model
        self.ollama_host = ollama_host.rstrip("/")
        self.enable_summary = enable_summary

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

    @staticmethod
    def count_japanese_chars(text):
        """空白・改行を除いた文字数を返す"""
        if not text:
            return 0
        return len(re.sub(r"\s+", "", text))

    def load_joined_card_texts(self, output_folder, parent_dir, card_ids):
        """text 配列の ID が指す text.txt を改行区切りで結合する（欠損は空文字）"""
        lines = []
        for card_id in card_ids:
            pad_id = str(card_id).zfill(6)
            text_path = os.path.join(output_folder, "scenes", parent_dir, pad_id, "text.txt")
            if os.path.isfile(text_path):
                with open(text_path, "r", encoding="utf-8") as f:
                    lines.append(f.read().strip())
            else:
                lines.append("")
        return "\n".join(lines)

    def _call_ollama_summarize(self, joined_text):
        """qwen2.5:14b で要約を生成する"""
        prompt = (
            "次の文字起こしテキストを、事実関係を保ったまま日本語で簡潔に要約してください。"
            "余計な前置きや箇条書きの装飾は不要です。\n\n"
            f"{joined_text}"
        )

        if ollama_client is not None:
            try:
                resp = ollama_client.generate(
                    model=self.ollama_model,
                    prompt=prompt,
                    options={"temperature": 0.2},
                )
                summary = str(resp.get("response", "")).strip()
                if summary:
                    return summary
            except Exception:
                pass

        payload = json.dumps(
            {
                "model": self.ollama_model,
                "prompt": prompt,
                "stream": False,
                "options": {"temperature": 0.2},
            }
        ).encode("utf-8")
        req = urllib.request.Request(
            f"{self.ollama_host}/api/generate",
            data=payload,
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=120) as res:
                body = json.loads(res.read().decode("utf-8"))
                summary = str(body.get("response", "")).strip()
                if summary:
                    return summary
        except (urllib.error.URLError, TimeoutError, ValueError, KeyError):
            pass

        return joined_text

    def build_summary(self, joined_text):
        """文字数閾値以下ならそのまま返し、超える場合のみ Ollama で要約する"""
        if not self.enable_summary:
            return joined_text
        if self.count_japanese_chars(joined_text) <= self.summary_char_threshold:
            return joined_text
        return self._call_ollama_summarize(joined_text)

    def build_scene_cards(self, card_entries, output_folder=None, parent_dir=""):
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

        for card in merged_cards:
            if output_folder and parent_dir:
                joined_text = self.load_joined_card_texts(
                    output_folder, parent_dir, card["text"]
                )
            else:
                joined_text = "\n".join(card["text"])
            card["summary"] = self.build_summary(joined_text)

        return merged_cards

    def attach_summaries_to_existing_js(self, output_folder, js_filename="integrateData.js"):
        """既存 integrateData.js を読み込み、各カードの summary を埋めて上書き保存する"""
        js_path = os.path.join(output_folder, js_filename)
        with open(js_path, "r", encoding="utf-8") as f:
            raw = f.read().strip()

        match = re.match(r"^const\s+integrateAllData\s*=\s*(.*);\s*$", raw, re.DOTALL)
        if not match:
            raise ValueError(f"integrateData.js の形式を解釈できません: {js_path}")

        all_data = json.loads(match.group(1))
        for scene in all_data:
            parent_dir = str(scene.get("parentDir", ""))
            for card in scene.get("cards", []):
                card_ids = card.get("text", [])
                joined_text = self.load_joined_card_texts(output_folder, parent_dir, card_ids)
                card["summary"] = self.build_summary(joined_text)

        json_text = json.dumps(all_data, ensure_ascii=False, indent=2)
        with open(js_path, "w", encoding="utf-8") as f:
            f.write(f"const integrateAllData = {json_text};\n")
        return js_path

    def write_integrate_data_js(self, output_folder, scenes_data):
        """output_folder/integrateData.js を出力する"""
        all_data = []
        for scene in scenes_data:
            parent_dir = scene["parentDir"]
            card_entries = scene["cards"]
            all_data.append(
                {
                    "parentDir": parent_dir,
                    "cards": self.build_scene_cards(
                        card_entries,
                        output_folder=output_folder,
                        parent_dir=parent_dir,
                    ),
                }
            )

        out_path = os.path.join(output_folder, "integrateData.js")
        json_text = json.dumps(all_data, ensure_ascii=False, indent=2)
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(f"const integrateAllData = {json_text};\n")
        return out_path