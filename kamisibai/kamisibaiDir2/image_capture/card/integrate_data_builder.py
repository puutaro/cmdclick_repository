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
        reading_analyzer=None,
        mark_summary_conflicts=True,
    ):
        self.similarity_threshold = similarity_threshold
        self.other_ratio_threshold = other_ratio_threshold
        self.summary_char_threshold = summary_char_threshold
        self.ollama_model = ollama_model
        self.ollama_host = ollama_host.rstrip("/")
        self.enable_summary = enable_summary
        self.reading_analyzer = reading_analyzer
        self.mark_summary_conflicts = mark_summary_conflicts

    @staticmethod
    def normalize_speaker(speaker):
        """話者名を正規化する（空・欠損は UNK）"""
        if not isinstance(speaker, str):
            return "UNK"
        trimmed = speaker.strip()
        return trimmed if trimmed else "UNK"

    @staticmethod
    def count_japanese_chars(text):
        """空白・改行を除いた文字数を返す"""
        if not text:
            return 0
        return len(re.sub(r"\s+", "", text))

    def load_card_text(self, output_folder, parent_dir, card_id):
        """単一カードの text.txt を読み込む（欠損は空文字）"""
        if not output_folder or not parent_dir:
            return ""
        pad_id = str(card_id).zfill(6)
        text_path = os.path.join(output_folder, "scenes", parent_dir, pad_id, "text.txt")
        if os.path.isfile(text_path):
            with open(text_path, "r", encoding="utf-8") as f:
                return f.read().strip()
        return ""

    def load_joined_card_texts(self, output_folder, parent_dir, card_ids):
        """card_ids が指す text.txt を改行区切りで結合する（欠損は空文字）"""
        return "\n".join(
            self.load_card_text(output_folder, parent_dir, card_id)
            for card_id in card_ids
        )

    @staticmethod
    def extract_text_ids_from_text_infos(text_infos):
        """textInfos オブジェクト配列から textId 一覧を取り出す"""
        if not isinstance(text_infos, list):
            return []
        ids = []
        for item in text_infos:
            if isinstance(item, dict) and "textId" in item:
                ids.append(str(item["textId"]))
        return ids

    def _call_ollama_summarize(self, joined_text):
        """qwen2.5:14b で要約を生成する。成否フラグも返す"""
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
                    return summary, True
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
                    return summary, True
        except (urllib.error.URLError, TimeoutError, ValueError, KeyError):
            pass

        return "", False

    def build_summary_with_meta(
        self,
        joined_text,
        conflict_map=None,
        term_counts=None,
        ocr_terms=None,
        prompt_reading_map=None,
    ):
        """Ollamaで要約できた場合のみ (summary, True) を返し、それ以外は ("", False) を返す"""
        if not self.enable_summary:
            return "", False
        if self.count_japanese_chars(joined_text) <= self.summary_char_threshold:
            return "", False

        summary, is_by_ai = self._call_ollama_summarize(joined_text)
        if not is_by_ai or not summary:
            return "", False

        marked = self._apply_summary_conflict_marks(
            summary,
            conflict_map=conflict_map,
            term_counts=term_counts,
            ocr_terms=ocr_terms,
            prompt_reading_map=prompt_reading_map,
        )
        return marked, True

    def _apply_summary_conflict_marks(
        self,
        summary,
        conflict_map=None,
        term_counts=None,
        ocr_terms=None,
        prompt_reading_map=None,
    ):
        """要約文に既存の同音異語・OCR・prompt名詞競合マークを付与する（二重ラップ防止）"""
        if not summary or not self.mark_summary_conflicts or self.reading_analyzer is None:
            return summary
        if "【⚠️" in summary:
            return summary

        marked, _, _ = self.reading_analyzer.mark_review_terms(
            summary,
            conflict_map or {},
            term_counts or Counter(),
            ocr_terms or [],
            prompt_reading_map or {},
        )
        return marked

    def _collect_scene_conflict_context(self, output_folder, parent_dir):
        """既存出力からシーン単位の競合コンテキストを復元する"""
        conflict_map = {}
        term_counts = Counter()
        ocr_terms = []
        seen_ocr = set()

        scene_dir = os.path.join(output_folder, "scenes", parent_dir)
        if os.path.isdir(scene_dir):
            for entry in sorted(os.listdir(scene_dir)):
                card_dir = os.path.join(scene_dir, entry)
                if not os.path.isdir(card_dir):
                    continue

                cfg_path = os.path.join(card_dir, "card_config.json")
                if os.path.isfile(cfg_path):
                    try:
                        with open(cfg_path, "r", encoding="utf-8") as f:
                            cfg = json.load(f)
                    except Exception:
                        cfg = {}

                    hotwords = str(cfg.get("ocr_hotwords_rolling", ""))
                    for tok in hotwords.split():
                        if tok and tok not in seen_ocr:
                            seen_ocr.add(tok)
                            ocr_terms.append(tok)

                    for item in cfg.get("review_terms", []):
                        term = item.get("term")
                        if not term:
                            continue
                        term_counts[term] = max(term_counts[term], int(item.get("count", 1) or 1))
                        conflict_map[term] = {
                            "reading": item.get("reading", ""),
                            "candidates": list(item.get("candidates", [])),
                            "mass_word": list(item.get("mass_word", [])),
                            "second_mass_word": list(item.get("second_mass_word", [])),
                            "count": term_counts[term],
                            "reason": "homophone_group",
                        }

        prompt_reading_map = {}
        cfg_path = os.path.join(output_folder, "config.json")
        if self.reading_analyzer is not None and os.path.isfile(cfg_path):
            try:
                with open(cfg_path, "r", encoding="utf-8") as f:
                    proj = json.load(f)
                prompt_nouns = proj.get("initial_prompt_nouns", [])
                if prompt_nouns:
                    prompt_reading_map = self.reading_analyzer.build_reading_map(prompt_nouns)
            except Exception:
                prompt_reading_map = {}

        return conflict_map, term_counts, ocr_terms, prompt_reading_map

    def _build_text_infos_entries(self, card_ids, speakers_by_id):
        """textInfos 配列用の {"speaker": ..., "textId": ...} を構築する"""
        return [
            {
                "speaker": self.normalize_speaker(speakers_by_id.get(str(cid), "UNK")),
                "textId": str(cid),
            }
            for cid in card_ids
        ]

    def build_scene_cards(
        self,
        card_entries,
        output_folder=None,
        parent_dir="",
        conflict_map=None,
        term_counts=None,
        ocr_terms=None,
        prompt_reading_map=None,
    ):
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

        speakers_by_id = {}
        merged_cards = []
        prev_speaker = None
        prev_is_other = False

        for entry in card_entries:
            card_id = str(entry["id"])
            raw_speaker = self.normalize_speaker(entry.get("speaker"))
            is_other = raw_speaker in other_speakers
            output_speaker = "other" if is_other else raw_speaker
            speakers_by_id[card_id] = output_speaker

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
                prev["_cardIds"].append(card_id)
                prev["endTime"] = end_time
            else:
                merged_cards.append(
                    {
                        "inteId": f"{len(merged_cards):06d}",
                        "startTime": start_time,
                        "endTime": end_time,
                        "_cardIds": [card_id],
                    }
                )

            prev_speaker = output_speaker
            prev_is_other = is_other

        result_cards = []
        for card in merged_cards:
            card_ids = card["_cardIds"]
            text_infos_entries = self._build_text_infos_entries(card_ids, speakers_by_id)
            if output_folder and parent_dir:
                joined_text = self.load_joined_card_texts(output_folder, parent_dir, card_ids)
            else:
                joined_text = "\n".join(card_ids)
            summary, is_by_ai = self.build_summary_with_meta(
                joined_text,
                conflict_map=conflict_map,
                term_counts=term_counts,
                ocr_terms=ocr_terms,
                prompt_reading_map=prompt_reading_map,
            )
            result_cards.append(
                {
                    "inteId": card["inteId"],
                    "startTime": card["startTime"],
                    "endTime": card["endTime"],
                    "textInfos": text_infos_entries,
                    "summary": summary,
                    "isByAiSummary": bool(is_by_ai),
                }
            )

        return result_cards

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
            conflict_map, term_counts, ocr_terms, prompt_reading_map = (
                self._collect_scene_conflict_context(output_folder, parent_dir)
            )
            for card in scene.get("cards", []):
                card_ids = self.extract_text_ids_from_text_infos(card.get("textInfos", []))
                joined_text = self.load_joined_card_texts(output_folder, parent_dir, card_ids)
                summary, is_by_ai = self.build_summary_with_meta(
                    joined_text,
                    conflict_map=conflict_map,
                    term_counts=term_counts,
                    ocr_terms=ocr_terms,
                    prompt_reading_map=prompt_reading_map,
                )
                card["summary"] = summary
                card["isByAiSummary"] = bool(is_by_ai)

        json_text = json.dumps(all_data, ensure_ascii=False, indent=2)
        with open(js_path, "w", encoding="utf-8") as f:
            f.write(f"const integrateAllData = {json_text};\n")
        return js_path

    def write_integrate_data_js(
        self,
        output_folder,
        scenes_data,
        conflict_map=None,
        term_counts=None,
        ocr_terms=None,
        prompt_reading_map=None,
    ):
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
                        conflict_map=conflict_map,
                        term_counts=term_counts,
                        ocr_terms=ocr_terms,
                        prompt_reading_map=prompt_reading_map,
                    ),
                }
            )

        out_path = os.path.join(output_folder, "integrateData.js")
        json_text = json.dumps(all_data, ensure_ascii=False, indent=2)
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(f"const integrateAllData = {json_text};\n")
        return out_path