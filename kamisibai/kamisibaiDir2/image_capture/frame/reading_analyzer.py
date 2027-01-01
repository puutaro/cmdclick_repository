from collections import Counter, defaultdict

from const.constants import (
    HIGH_COMPRESSION_THRESHOLD,
    HIGH_NO_SPEECH_THRESHOLD,
    LOW_LOGPROB_THRESHOLD,
    TOKEN_PATTERN,
)

try:
    import pytesseract
except ImportError:
    pytesseract = None

try:
    from sudachipy import dictionary as sudachi_dictionary
    from sudachipy import tokenizer as sudachi_tokenizer

    SUDACHI_TOKENIZER = sudachi_dictionary.Dictionary().create()
except Exception:
    sudachi_tokenizer = None
    SUDACHI_TOKENIZER = None

try:
    from pykakasi import kakasi as pykakasi_cls

    KAKASI_CONVERTER = pykakasi_cls()
except Exception:
    KAKASI_CONVERTER = None


class ReadingAnalyzer:
    """OCR語彙抽出、読み取得、同音異語競合収集、要確認マーク付与を担当する"""

    def __init__(self, tokenizer=SUDACHI_TOKENIZER, kakasi_converter=KAKASI_CONVERTER):
        self.sudachi_tokenizer = tokenizer
        self.kakasi_converter = kakasi_converter

    @staticmethod
    def extract_ocr_terms(frame, lang="jpn+eng"):
        """フレームから 2文字以上の漢字・カタカナ・英数字トークンを重複除去して抽出する"""
        if pytesseract is None:
            return []

        try:
            raw_text = pytesseract.image_to_string(frame, lang=lang)
        except Exception:
            return []

        terms = []
        seen = set()
        for token in TOKEN_PATTERN.findall(raw_text):
            if token in seen:
                continue
            seen.add(token)
            terms.append(token)
        return terms

    @staticmethod
    def update_rolling_hotwords(prev_terms, curr_terms, max_chars=50):
        """新しい重複なし語彙を優先して先頭に置き、max_chars 以内に収めた文字列と語彙リストを返す"""
        merged = []
        seen = set()

        for term in curr_terms + prev_terms:
            if term in seen:
                continue
            seen.add(term)
            merged.append(term)

        selected = []
        total_len = 0
        for term in merged:
            add_len = len(term) if not selected else len(term) + 1
            if total_len + add_len > max_chars:
                break
            selected.append(term)
            total_len += add_len

        return " ".join(selected), selected

    def get_reading(self, token):
        """トークンの読み（カタカナ）を取得する。ライブラリがない場合は空文字を返す"""
        if self.sudachi_tokenizer is not None and sudachi_tokenizer is not None:
            try:
                mode = sudachi_tokenizer.Tokenizer.SplitMode.C
                morphemes = self.sudachi_tokenizer.tokenize(token, mode)
                return "".join(m.reading_form() for m in morphemes)
            except Exception:
                pass

        if self.kakasi_converter is not None:
            try:
                converted = self.kakasi_converter.convert(token)
                return "".join(item.get("kana", "") for item in converted)
            except Exception:
                pass

        return ""

    def extract_prompt_nouns(self, prompt):
        """initial_prompt から形態素解析で名詞（2文字以上・重複除去）を抽出する"""
        if not prompt or not prompt.strip():
            return []

        nouns = []
        seen = set()

        if self.sudachi_tokenizer is not None and sudachi_tokenizer is not None:
            try:
                mode = sudachi_tokenizer.Tokenizer.SplitMode.C
                morphemes = self.sudachi_tokenizer.tokenize(prompt, mode)
                for m in morphemes:
                    pos = m.part_of_speech()
                    if not pos or pos[0] != "名詞":
                        continue
                    surface = m.surface().strip()
                    if len(surface) < 2 or surface in seen:
                        continue
                    if not TOKEN_PATTERN.fullmatch(surface):
                        continue
                    seen.add(surface)
                    nouns.append(surface)
                return nouns
            except Exception:
                pass

        return []

    def build_reading_map(self, terms):
        """語彙リストから 読み -> [表記...] のマップを作る"""
        reading_map = defaultdict(list)
        seen = set()
        for term in terms:
            if term in seen:
                continue
            seen.add(term)
            reading = self.get_reading(term)
            if reading and term not in reading_map[reading]:
                reading_map[reading].append(term)
        return reading_map

    @staticmethod
    def is_low_confidence_segment(segment):
        """Whisperセグメントの音響・信頼度指標から怪しい区間か判定する（参考用）"""
        avg_logprob = getattr(segment, "avg_logprob", 0.0)
        no_speech_prob = getattr(segment, "no_speech_prob", 0.0)
        compression_ratio = getattr(segment, "compression_ratio", 0.0)

        if avg_logprob < LOW_LOGPROB_THRESHOLD:
            return True
        if no_speech_prob > HIGH_NO_SPEECH_THRESHOLD:
            return True
        if compression_ratio > HIGH_COMPRESSION_THRESHOLD:
            return True
        return False

    def collect_homophone_conflicts(self, segments):
        """動画全体から同音異語グループ（2表記以上・同数除外なし）と各グループの mass_word / second_mass_word 配列を集める"""
        reading_to_counts = defaultdict(Counter)
        term_counts = Counter()

        for seg in segments:
            text = seg.text.strip()
            for token in TOKEN_PATTERN.findall(text):
                term_counts[token] += 1
                reading = self.get_reading(token)
                if reading:
                    reading_to_counts[reading][token] += 1

        conflict_candidates = {}

        for reading, counts in reading_to_counts.items():
            if len(counts) < 2:
                continue

            max_count = max(counts.values())
            mass_words = [w for w, c in counts.items() if c == max_count]

            lower_counts = [(w, c) for w, c in counts.items() if c < max_count]
            if lower_counts:
                second_max_count = max(c for _, c in lower_counts)
                second_mass_words = [w for w, c in lower_counts if c == second_max_count]
            else:
                second_mass_words = []

            unique_terms = list(counts.keys())

            for term in unique_terms:
                others = [t for t in unique_terms if t != term]
                conflict_candidates[term] = {
                    "reading": reading,
                    "candidates": others,
                    "mass_word": mass_words,
                    "second_mass_word": second_mass_words,
                    "count": term_counts[term],
                    "reason": "homophone_group",
                }

        return conflict_candidates, term_counts

    def mark_review_terms(self, text, conflict_map, term_counts, ocr_terms, prompt_reading_map=None):
        """セグメント信頼度によらず、同音異語・OCR競合・initial_prompt名詞競合を非置換で【⚠️語[...]】化する"""
        if not text:
            return text, [], []

        ocr_reading_map = self.build_reading_map(ocr_terms)
        if prompt_reading_map is None:
            prompt_reading_map = {}

        marked_text = text
        review_items = []
        corrects = []
        matches = list(TOKEN_PATTERN.finditer(text))

        for m in reversed(matches):
            token = m.group(0)
            reading = self.get_reading(token)

            info = conflict_map.get(token)
            ocr_candidates = []
            if reading and reading in ocr_reading_map:
                ocr_candidates = [t for t in ocr_reading_map[reading] if t != token]

            initial_words = []
            if reading and reading in prompt_reading_map:
                initial_words = [t for t in prompt_reading_map[reading] if t != token]

            if info is None and not ocr_candidates and not initial_words:
                continue

            mass_words = list(info["mass_word"]) if info else []
            second_mass_words = list(info["second_mass_word"]) if info else []
            ocr_word = ocr_candidates[0] if ocr_candidates else None

            if token in mass_words:
                other_mass = [w for w in mass_words if w != token]
                if other_mass:
                    mass_suffix_words = other_mass
                else:
                    mass_suffix_words = second_mass_words
            else:
                mass_suffix_words = mass_words

            suffix_terms = []
            seen_suffix = set()

            for cand in ocr_candidates + initial_words + mass_suffix_words:
                if not cand or cand == token or cand in seen_suffix:
                    continue
                seen_suffix.add(cand)
                suffix_terms.append(cand)

            suffix = "".join(f"[{w}]" for w in suffix_terms)

            start, end = m.span()
            wrapped = f"【⚠️{token}{suffix}】"
            marked_text = marked_text[:start] + wrapped + marked_text[end:]

            reasons = []
            if info is not None:
                reasons.append(info["reason"])
            if ocr_candidates:
                reasons.append("ocr_homophone_conflict")
            if initial_words:
                reasons.append("initial_prompt_homophone_conflict")

            review_items.append(
                {
                    "term": token,
                    "reading": reading or (info["reading"] if info else ""),
                    "candidates": info["candidates"] if info else [],
                    "ocr_candidates": ocr_candidates,
                    "initial_words": initial_words,
                    "mass_word": mass_words,
                    "second_mass_word": second_mass_words,
                    "count": term_counts.get(token, 0),
                    "reason": "+".join(reasons),
                }
            )

            corrects.append(
                {
                    "suspicious_word": token,
                    "ocr_word": ocr_word,
                    "initial_words": initial_words,
                    "mass_word": mass_words,
                    "second_mass_word": second_mass_words,
                }
            )

        review_items.reverse()
        corrects.reverse()
        return marked_text, review_items, corrects