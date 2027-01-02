from collections import Counter
import json
import os
import re
import urllib.error
import urllib.request

from card.integrate_data_builder import IntegrateDataBuilder, ollama_client


class IntegrateDataLevel2Builder(IntegrateDataBuilder):
    """類似度閾値以上の隣接カードを話者不問で集約し、integrateDataLevel2.js を生成する"""

    @staticmethod
    def format_summary_linebreaks(text):
        """「。」の直後で改行する。末尾の「。」の後ろには改行を付けない。箇条書き行は維持する"""
        if not text:
            return text
        normalized = text.replace("\r\n", "\n").replace("\r", "\n")
        lines = []
        for line in normalized.split("\n"):
            stripped = line.lstrip()
            if stripped.startswith(("・", "- ", "* ")):
                lines.append(line)
            else:
                lines.append(
                    re.sub(r"。([」』）］】》〉】]*)(?!\s*$)", r"。\1\n", line)
                )
        return "\n".join(lines)

    @staticmethod
    def _parse_js_array(js_path, var_name):
        if not os.path.isfile(js_path):
            return []
        with open(js_path, "r", encoding="utf-8") as f:
            raw = f.read().strip()
        pattern = rf"^const\s+{re.escape(var_name)}\s*=\s*(.*);\s*$"
        match = re.match(pattern, raw, re.DOTALL)
        if not match:
            return []
        try:
            return json.loads(match.group(1))
        except Exception:
            return []

    def _load_level1_summary_lookup(self, output_folder, js_filename="integrateData.js"):
        """既存 integrateData.js から (parentDir, tuple(textIds)) -> summary の辞書を作る"""
        lookup = {}
        if not output_folder:
            return lookup
        js_path = os.path.join(output_folder, js_filename)
        scenes = self._parse_js_array(js_path, "integrateAllData")
        for scene in scenes:
            parent_dir = str(scene.get("parentDir", ""))
            for card in scene.get("cards", []):
                summary = card.get("summary")
                text_ids = card.get("textIds")
                if isinstance(summary, str) and summary.strip() and isinstance(text_ids, list):
                    key = (parent_dir, tuple(str(x) for x in text_ids))
                    lookup[key] = summary
        return lookup

    def _load_card_texts_map(self, output_folder, parent_dir, card_ids):
        """card_id -> text.txt の辞書を返す"""
        texts = {}
        for card_id in card_ids:
            cid = str(card_id)
            pad_id = cid.zfill(6)
            text_path = os.path.join(output_folder, "scenes", parent_dir, pad_id, "text.txt")
            if os.path.isfile(text_path):
                with open(text_path, "r", encoding="utf-8") as f:
                    texts[cid] = f.read().strip()
            else:
                texts[cid] = ""
        return texts

    @staticmethod
    def _normalize_speaker_label_for_prompt(label):
        """A / B などの単一英字を Ollama が話者として認識しやすい表記へ寄せる"""
        s = (label or "").strip()
        if not s:
            return "話者不明"
        if re.fullmatch(r"[A-Za-zＡ-Ｚ]", s):
            upper = s.translate(str.maketrans("Ａ-Ｚ", "A-Z")).upper()
            return f"話者{upper}"
        return s

    def _build_ollama_input(self, output_folder, parent_dir, card_ids, speakers_by_id, is_same_speaker):
        """Ollama に渡す入力テキストを整形する"""
        if not output_folder or not parent_dir:
            return "\n".join(str(x) for x in card_ids)

        texts_map = self._load_card_texts_map(output_folder, parent_dir, card_ids)
        lines = [texts_map.get(str(cid), "") for cid in card_ids]

        if is_same_speaker:
            return "\n".join(lines)

        formatted = []
        other_seq = 0
        for cid, text in zip(card_ids, lines):
            sp = self.normalize_speaker(speakers_by_id.get(str(cid), "UNK"))
            if sp in ("other", "UNK"):
                other_seq += 1
                label = f"other{other_seq}"
            else:
                label = self._normalize_speaker_label_for_prompt(sp)
            formatted.append(f"{label}：「{text}」")
        return "\n".join(formatted)

    def _call_ollama_summarize_mixed(self, joined_text):
        """話者混在ブロック向け：短い指示と1例でやり取りを要約する"""
        system_prompt = (
            "各行は「話者：「発言」」の会話ログです。"
            "話者ごとの要約は不要で、やり取り全体の要点を日本語で簡潔にまとめてください。"
            "前置きは不要です。要約が難しい場合は「・ 」で箇条書きにしてください。"
        )
        prompt = (
            "例:\n"
            "話者A：「予算は削れない」\n"
            "話者B：「ならスコープを絞ろう」\n"
            "→ 予算を維持したまま対象範囲を縮小する方針で調整した。\n\n"
            f"{joined_text}"
        )

        if ollama_client is not None:
            try:
                resp = ollama_client.generate(
                    model=self.ollama_model,
                    system=system_prompt,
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
                "system": system_prompt,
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

    def build_summary_for_block(
        self,
        joined_text,
        is_same_speaker,
        conflict_map=None,
        term_counts=None,
        ocr_terms=None,
        prompt_reading_map=None,
    ):
        """同一話者は既存 build_summary、混在時は会話ログ向けプロンプトで要約する"""
        if is_same_speaker:
            return self.build_summary(
                joined_text,
                conflict_map=conflict_map,
                term_counts=term_counts,
                ocr_terms=ocr_terms,
                prompt_reading_map=prompt_reading_map,
            )

        if not self.enable_summary:
            return joined_text
        if self.count_japanese_chars(joined_text) <= self.summary_char_threshold:
            return joined_text

        summary = self._call_ollama_summarize_mixed(joined_text)
        if summary == joined_text:
            return summary
        return self._apply_summary_conflict_marks(
            summary,
            conflict_map=conflict_map,
            term_counts=term_counts,
            ocr_terms=ocr_terms,
            prompt_reading_map=prompt_reading_map,
        )

    def build_scene_cards_level2(
        self,
        card_entries,
        output_folder=None,
        parent_dir="",
        conflict_map=None,
        term_counts=None,
        ocr_terms=None,
        prompt_reading_map=None,
        level1_summary_lookup=None,
    ):
        """隣接かつ類似度閾値以上のカードを話者不問で集約し、Level 2 cards 配列を生成する"""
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

        speakers_by_id = {}
        blocks = []

        for entry in card_entries:
            card_id = str(entry["id"])
            raw_speaker = self.normalize_speaker(entry.get("speaker"))
            norm_speaker = "other" if raw_speaker in other_speakers else raw_speaker
            speakers_by_id[card_id] = norm_speaker

            start_time = entry["start_time"]
            end_time = entry["end_time"]
            sim_raw = entry.get("before_similarity")
            sim = None
            if sim_raw is not None and not isinstance(sim_raw, bool):
                try:
                    sim = float(sim_raw)
                except (TypeError, ValueError):
                    sim = None

            can_merge = len(blocks) > 0 and sim is not None and sim >= self.similarity_threshold
            if can_merge:
                prev = blocks[-1]
                prev["textIds"].append(card_id)
                prev["rawSpeakers"].append(norm_speaker)
                prev["endTime"] = end_time
            else:
                blocks.append(
                    {
                        "startTime": start_time,
                        "endTime": end_time,
                        "textIds": [card_id],
                        "rawSpeakers": [norm_speaker],
                    }
                )

        lookup = level1_summary_lookup if level1_summary_lookup is not None else {}
        merged_cards = []

        for idx, block in enumerate(blocks):
            text_ids = block["textIds"]
            unique_speakers = list(dict.fromkeys(block["rawSpeakers"]))
            is_same_speaker = len(unique_speakers) == 1 and unique_speakers[0] != "other"
            output_speaker = unique_speakers[0] if is_same_speaker else "other"

            reused_summary = None
            if is_same_speaker:
                reused_summary = lookup.get((str(parent_dir), tuple(text_ids)))

            if reused_summary is not None:
                summary = self.format_summary_linebreaks(reused_summary)
            else:
                ollama_input = self._build_ollama_input(
                    output_folder=output_folder,
                    parent_dir=parent_dir,
                    card_ids=text_ids,
                    speakers_by_id=speakers_by_id,
                    is_same_speaker=is_same_speaker,
                )
                summary = self.build_summary_for_block(
                    ollama_input,
                    is_same_speaker=is_same_speaker,
                    conflict_map=conflict_map,
                    term_counts=term_counts,
                    ocr_terms=ocr_terms,
                    prompt_reading_map=prompt_reading_map,
                )
                summary = self.format_summary_linebreaks(summary)

            merged_cards.append(
                {
                    "inteId": f"{idx:06d}",
                    "startTime": block["startTime"],
                    "endTime": block["endTime"],
                    "speaker": output_speaker,
                    "textIds": text_ids,
                    "summary": summary,
                }
            )

        return merged_cards

    def write_integrate_data_level2_js(
        self,
        output_folder,
        scenes_data,
        conflict_map=None,
        term_counts=None,
        ocr_terms=None,
        prompt_reading_map=None,
        js_filename="integrateDataLevel2.js",
        reuse_level1_summary=True,
    ):
        """output_folder/integrateDataLevel2.js を出力する"""
        lookup = (
            self._load_level1_summary_lookup(output_folder)
            if reuse_level1_summary
            else {}
        )
        all_data = []
        for scene in scenes_data:
            parent_dir = scene["parentDir"]
            card_entries = scene["cards"]
            all_data.append(
                {
                    "parentDir": parent_dir,
                    "cards": self.build_scene_cards_level2(
                        card_entries,
                        output_folder=output_folder,
                        parent_dir=parent_dir,
                        conflict_map=conflict_map,
                        term_counts=term_counts,
                        ocr_terms=ocr_terms,
                        prompt_reading_map=prompt_reading_map,
                        level1_summary_lookup=lookup,
                    ),
                }
            )

        out_path = os.path.join(output_folder, js_filename)
        json_text = json.dumps(all_data, ensure_ascii=False, indent=2)
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(f"const integrateAllDataLevel2 = {json_text};\n")
        return out_path