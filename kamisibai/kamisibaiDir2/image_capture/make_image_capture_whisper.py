import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from collections import Counter, defaultdict

import cv2
import numpy as np
from faster_whisper import WhisperModel

try:
    import pytesseract
except ImportError:
    pytesseract = None

# 読み取得用（どちらか入っていれば自動使用）
try:
    from sudachipy import dictionary as sudachi_dictionary
    from sudachipy import tokenizer as sudachi_tokenizer

    SUDACHI_TOKENIZER = sudachi_dictionary.Dictionary().create()
except Exception:
    SUDACHI_TOKENIZER = None

try:
    from pykakasi import kakasi as pykakasi_cls

    KAKASI_CONVERTER = pykakasi_cls()
except Exception:
    KAKASI_CONVERTER = None

# 話者埋め込み用（ECAPA-TDNN）
try:
    import torch
    import torchaudio
    from speechbrain.inference.speaker import EncoderClassifier

    SPEECHBRAIN_AVAILABLE = True
except Exception:
    torch = None
    torchaudio = None
    EncoderClassifier = None
    SPEECHBRAIN_AVAILABLE = False

# 階層的クラスタリング用
try:
    from scipy.cluster.hierarchy import fcluster, linkage
    from scipy.spatial.distance import pdist

    SCIPY_CLUSTER_AVAILABLE = True
except Exception:
    SCIPY_CLUSTER_AVAILABLE = False


TOKEN_PATTERN = re.compile(r"[A-Za-z0-9\u4e00-\u9fff\u30a0-\u30ff]{2,}")

# 診断用メタデータとして残す閾値定数
LOW_LOGPROB_THRESHOLD = -0.6
HIGH_NO_SPEECH_THRESHOLD = 0.3
HIGH_COMPRESSION_THRESHOLD = 2.2

# 話者分離の既定パラメータ
MIN_EMBEDDING_DURATION_SEC = 0.8
DEFAULT_SPEAKER_THRESHOLD = 0.65


class ConsoleProgressReporter:
    """コンソール上の経過時間表示・時刻整形を担当する"""

    def __init__(self, start_time):
        self.start_time = start_time

    def clear_screen(self):
        sys.stdout.write("\033[2J\033[H\n")

    def update_timer(self):
        """最上部に経過時間を固定表示する"""
        elapsed = time.time() - self.start_time
        sys.stdout.write("\033[s")
        sys.stdout.write("\033[1;1H")
        sys.stdout.write(f"\033[1;33m[ 累計経過時間: {elapsed:7.2f}s ]\033[0m")
        sys.stdout.write("\033[u")
        sys.stdout.flush()

    @staticmethod
    def format_timestamp(seconds):
        """秒数を MM:SS 形式に変換する"""
        m, s = divmod(int(seconds), 60)
        return f"{m:02d}:{s:02d}"


class AudioPreprocessor:
    """ffmpeg を用いた音声前処理と波形読み込みを担当する"""

    @staticmethod
    def build_preprocessed_wav(video_path, wav_path):
        """尺を維持したまま 16kHz / mono / 軽度ハイパス / loudnorm の WAV を生成する"""
        if shutil.which("ffmpeg") is None:
            raise RuntimeError("ffmpeg が見つかりません。PATH を確認してください。")

        cmd = [
            "ffmpeg",
            "-y",
            "-loglevel",
            "error",
            "-i",
            video_path,
            "-vn",
            "-ac",
            "1",
            "-ar",
            "16000",
            "-af",
            "highpass=f=80,loudnorm=I=-16:TP=-1.5:LRA=11",
            "-c:a",
            "pcm_s16le",
            wav_path,
        ]
        subprocess.run(cmd, check=True)

    @staticmethod
    def load_wav_mono_16k(wav_path):
        """16kHz mono float32 波形を読み込む"""
        cmd = [
            "ffmpeg",
            "-y",
            "-loglevel",
            "error",
            "-i",
            wav_path,
            "-f",
            "s16le",
            "-ac",
            "1",
            "-ar",
            "16000",
            "pipe:1",
        ]
        proc = subprocess.run(cmd, check=True, stdout=subprocess.PIPE)
        samples = np.frombuffer(proc.stdout, dtype=np.int16).astype(np.float32) / 32768.0
        return samples, 16000


class FrameSimilarityAnalyzer:
    """画像特徴量（dHash + HSVヒストグラム）と直前フレーム類似度を計算する"""

    @staticmethod
    def compute_dhash_bits(gray_frame):
        """9x8 グレースケールから 64-bit dHash の uint8 配列を返す"""
        resized = cv2.resize(gray_frame, (9, 8), interpolation=cv2.INTER_AREA)
        diff = resized[:, 1:] > resized[:, :-1]
        return diff.astype(np.uint8).flatten()

    @staticmethod
    def compute_hsv_hist(bgr_frame):
        """正規化済み HSV ヒストグラムを返す"""
        hsv = cv2.cvtColor(bgr_frame, cv2.COLOR_BGR2HSV)
        hist = cv2.calcHist([hsv], [0, 1], None, [16, 16], [0, 180, 0, 256])
        cv2.normalize(hist, hist, alpha=0.0, beta=1.0, norm_type=cv2.NORM_MINMAX)
        return hist.astype(np.float32)

    @classmethod
    def compute_frame_signature(cls, bgr_frame):
        """画像比較用の特徴量（dHash + HSVヒストグラム）を返す"""
        if bgr_frame is None or bgr_frame.size == 0:
            return None
        gray = cv2.cvtColor(bgr_frame, cv2.COLOR_BGR2GRAY)
        return {
            "dhash": cls.compute_dhash_bits(gray),
            "hist": cls.compute_hsv_hist(bgr_frame),
        }

    @staticmethod
    def compute_before_similarity(curr_sig, prev_sig):
        """直前画像との類似度（0.0〜1.0）を返す。比較不能時は None"""
        if curr_sig is None or prev_sig is None:
            return None

        hash_sim = 1.0 - float(np.mean(curr_sig["dhash"] != prev_sig["dhash"]))
        hist_corr = float(cv2.compareHist(curr_sig["hist"], prev_sig["hist"], cv2.HISTCMP_CORREL))
        hist_sim = max(0.0, min(1.0, (hist_corr + 1.0) * 0.5))
        score = 0.7 * hash_sim + 0.3 * hist_sim
        return round(max(0.0, min(1.0, score)), 4)


class ReadingAnalyzer:
    """OCR語彙抽出、読み取得、同音異語競合収集、要確認マーク付与を担当する"""

    def __init__(self, sudachi_tokenizer=SUDACHI_TOKENIZER, kakasi_converter=KAKASI_CONVERTER):
        self.sudachi_tokenizer = sudachi_tokenizer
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
        if self.sudachi_tokenizer is not None:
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

        if self.sudachi_tokenizer is not None:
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


class SpeakerDiarizer:
    """話者埋め込み抽出・階層的クラスタリング・話者記号付与を担当する"""

    def __init__(self, audio_preprocessor=None):
        self.audio_preprocessor = audio_preprocessor or AudioPreprocessor()

    @staticmethod
    def _l2_normalize(vec):
        norm = float(np.linalg.norm(vec))
        if norm <= 1e-12:
            return vec
        return vec / norm

    @classmethod
    def _fallback_acoustic_embedding(cls, audio_slice, sample_rate=16000):
        """SpeechBrain未導入時の軽量フォールバック特徴量（対数スペクトル統計）"""
        if audio_slice.size < sample_rate // 4:
            return None
        window = np.hanning(512)
        hop = 256
        frames = []
        for start in range(0, len(audio_slice) - 512 + 1, hop):
            seg = audio_slice[start : start + 512] * window
            spec = np.abs(np.fft.rfft(seg)) + 1e-8
            log_spec = np.log(spec)
            bins = np.array_split(log_spec, 32)
            feat = np.array([float(np.mean(b)) for b in bins], dtype=np.float32)
            frames.append(feat)
        if not frames:
            return None
        arr = np.vstack(frames)
        emb = np.concatenate([np.mean(arr, axis=0), np.std(arr, axis=0)])
        return cls._l2_normalize(emb)

    def extract_embeddings(self, wav_path, segments, cache_dir):
        """各セグメントの話者埋め込みベクトルを抽出する"""
        samples, sample_rate = self.audio_preprocessor.load_wav_mono_16k(wav_path)
        classifier = None
        backend = "fallback_spectral"

        if SPEECHBRAIN_AVAILABLE:
            try:
                savedir = os.path.join(cache_dir, "ecapa_tdnn")
                classifier = EncoderClassifier.from_hparams(
                    source="speechbrain/spkrec-ecapa-voxceleb",
                    savedir=savedir,
                    run_opts={"device": "cpu"},
                )
                backend = "ecapa_tdnn"
            except Exception:
                classifier = None
                backend = "fallback_spectral"

        embeddings = [None] * len(segments)
        for idx, seg in enumerate(segments):
            duration = max(0.0, seg.end - seg.start)
            if duration < MIN_EMBEDDING_DURATION_SEC:
                continue
            i0 = max(0, int(seg.start * sample_rate))
            i1 = min(len(samples), int(seg.end * sample_rate))
            audio_slice = samples[i0:i1]
            if audio_slice.size < sample_rate // 2:
                continue

            if classifier is not None:
                try:
                    tensor = torch.from_numpy(audio_slice).unsqueeze(0)
                    with torch.no_grad():
                        emb = classifier.encode_batch(tensor).squeeze().cpu().numpy()
                    embeddings[idx] = self._l2_normalize(emb.astype(np.float32))
                    continue
                except Exception:
                    pass

            embeddings[idx] = self._fallback_acoustic_embedding(audio_slice, sample_rate)

        return embeddings, backend

    @classmethod
    def cluster_embeddings_hierarchical(
        cls, embeddings, num_speakers=0, threshold=DEFAULT_SPEAKER_THRESHOLD
    ):
        """コサイン距離ベースの階層的クラスタリングでクラスタID配列を返す"""
        valid_indices = [i for i, e in enumerate(embeddings) if e is not None]
        labels = [-1] * len(embeddings)
        if not valid_indices:
            return labels

        mat = np.vstack([embeddings[i] for i in valid_indices])
        if len(valid_indices) == 1:
            labels[valid_indices[0]] = 0
            return labels

        if SCIPY_CLUSTER_AVAILABLE:
            dists = pdist(mat, metric="cosine")
            dists = np.nan_to_num(dists, nan=1.0)
            z = linkage(dists, method="average")
            if num_speakers and num_speakers > 0:
                k = min(num_speakers, len(valid_indices))
                cluster_ids = fcluster(z, t=k, criterion="maxclust")
            else:
                cluster_ids = fcluster(z, t=threshold, criterion="distance")
            for idx, cid in zip(valid_indices, cluster_ids):
                labels[idx] = int(cid) - 1
            return labels

        clusters = [[i] for i in valid_indices]
        centroids = [mat[k].copy() for k in range(len(valid_indices))]

        def cosine_dist(a, b):
            denom = float(np.linalg.norm(a) * np.linalg.norm(b))
            if denom <= 1e-12:
                return 1.0
            return 1.0 - float(np.dot(a, b) / denom)

        while len(clusters) > 1:
            best_dist = 999.0
            best_pair = None
            for a in range(len(clusters)):
                for b in range(a + 1, len(clusters)):
                    d = cosine_dist(centroids[a], centroids[b])
                    if d < best_dist:
                        best_dist = d
                        best_pair = (a, b)
            if best_pair is None:
                break
            if num_speakers and num_speakers > 0:
                if len(clusters) <= num_speakers:
                    break
            else:
                if best_dist > threshold:
                    break
            a, b = best_pair
            merged_indices = clusters[a] + clusters[b]
            merged_centroid = cls._l2_normalize(
                np.mean([embeddings[i] for i in merged_indices], axis=0)
            )
            clusters[a] = merged_indices
            centroids[a] = merged_centroid
            clusters.pop(b)
            centroids.pop(b)

        for cid, members in enumerate(clusters):
            for seg_idx in members:
                labels[seg_idx] = cid
        return labels

    @staticmethod
    def speaker_label_from_index(idx):
        """0 -> 'A', 1 -> 'B', ... 26 -> 'AA'"""
        chars = []
        n = idx
        while True:
            n, rem = divmod(n, 26)
            chars.append(chr(ord("A") + rem))
            if n == 0:
                break
            n -= 1
        return "".join(reversed(chars))

    def diarize_segments(
        self,
        wav_path,
        segments,
        cache_dir,
        num_speakers=0,
        threshold=DEFAULT_SPEAKER_THRESHOLD,
    ):
        """セグメント単位で話者記号（A, B, C...）と出現順のspeakersリストを返す"""
        if not segments:
            return [], [], "none"

        embeddings, backend = self.extract_embeddings(wav_path, segments, cache_dir)
        raw_clusters = self.cluster_embeddings_hierarchical(
            embeddings, num_speakers=num_speakers, threshold=threshold
        )

        cluster_to_symbol = {}
        speakers = []
        assigned = ["UNK"] * len(segments)

        for i, cid in enumerate(raw_clusters):
            if cid < 0:
                continue
            if cid not in cluster_to_symbol:
                symbol = self.speaker_label_from_index(len(cluster_to_symbol))
                cluster_to_symbol[cid] = symbol
                speakers.append(symbol)
            assigned[i] = cluster_to_symbol[cid]

        for i, label in enumerate(assigned):
            if label != "UNK":
                continue
            prev_lbl = assigned[i - 1] if i > 0 else "UNK"
            next_lbl = assigned[i + 1] if i + 1 < len(assigned) else "UNK"
            if prev_lbl != "UNK" and prev_lbl == next_lbl:
                assigned[i] = prev_lbl

        return assigned, speakers, backend


class CardExtractorPipeline:
    """文字起こし・話者分離・同音異語マーク付与・シーン/カード出力を統括する"""

    def __init__(
        self,
        audio_preprocessor=None,
        similarity_analyzer=None,
        reading_analyzer=None,
        speaker_diarizer=None,
        whisper_model_cls=WhisperModel,
    ):
        self.audio_preprocessor = audio_preprocessor or AudioPreprocessor()
        self.similarity_analyzer = similarity_analyzer or FrameSimilarityAnalyzer()
        self.reading_analyzer = reading_analyzer or ReadingAnalyzer()
        self.speaker_diarizer = speaker_diarizer or SpeakerDiarizer(self.audio_preprocessor)
        self.whisper_model_cls = whisper_model_cls

    def extract_cards(
        self,
        video_path,
        output_folder,
        prompt=None,
        lang="ja",
        model_size="base",
        vad_filter=False,
        bg_color="#ffffff",
        scene_title="",
        scene_dir_name="scene_01",
        enable_diarization=True,
        num_speakers=0,
        speaker_threshold=DEFAULT_SPEAKER_THRESHOLD,
    ):
        scenes_root = os.path.join(output_folder, "scenes")
        os.makedirs(scenes_root, exist_ok=True)

        reporter = ConsoleProgressReporter(time.time())
        reporter.clear_screen()

        with tempfile.TemporaryDirectory(prefix="whisper_prep_") as tmp_dir:
            wav_path = os.path.join(tmp_dir, "work_16k_mono.wav")

            print("[1/3] 音声整形・解析中...")
            reporter.update_timer()
            self.audio_preprocessor.build_preprocessed_wav(video_path, wav_path)

            model = self.whisper_model_cls(model_size, device="cpu", compute_type="int8")
            segments_gen, info = model.transcribe(
                wav_path,
                beam_size=5,
                initial_prompt=prompt,
                language=lang,
                vad_filter=vad_filter,
                condition_on_previous_text=False,
            )
            all_segments = []
            for segment in segments_gen:
                all_segments.append(segment)
                reporter.update_timer()
                sys.stdout.write(f"\r      解析進捗: {segment.end:7.2f}s / {info.duration:7.2f}s")
                sys.stdout.flush()

            speaker_labels = ["UNK"] * len(all_segments)
            speakers_list = []
            diarization_backend = "disabled"
            if enable_diarization:
                print("\n      話者埋め込み・階層的クラスタリング中...")
                reporter.update_timer()
                speaker_labels, speakers_list, diarization_backend = self.speaker_diarizer.diarize_segments(
                    wav_path,
                    all_segments,
                    cache_dir=tmp_dir,
                    num_speakers=num_speakers,
                    threshold=speaker_threshold,
                )

        print("\n[2/3] 全体情報 (config.json) 出力中...")
        title = os.path.splitext(os.path.basename(video_path))[0]
        conflict_map, term_counts = self.reading_analyzer.collect_homophone_conflicts(all_segments)
        prompt_nouns = self.reading_analyzer.extract_prompt_nouns(prompt)
        prompt_reading_map = self.reading_analyzer.build_reading_map(prompt_nouns)

        project_info = {
            "title": title,
            "background_color": bg_color,
            "source_video": os.path.abspath(video_path),
            "duration": info.duration,
            "language": lang,
            "model": model_size,
            "vad_filter": vad_filter,
            "total_segments": len(all_segments),
            "conflict_term_count": len(conflict_map),
            "conflict_rule": "homophone_group_2plus_variants_and_ocr_and_initial_prompt_nouns_all_segments",
            "initial_prompt_nouns": prompt_nouns,
            "speakers": speakers_list,
            "speaker_diarization": {
                "enabled": enable_diarization,
                "backend": diarization_backend,
                "num_speakers": num_speakers,
                "threshold": speaker_threshold,
            },
        }
        with open(os.path.join(output_folder, "config.json"), "w", encoding="utf-8") as f:
            json.dump(project_info, f, ensure_ascii=False, indent=2)

        scene_dir = os.path.join(scenes_root, scene_dir_name)
        os.makedirs(scene_dir, exist_ok=True)

        if scene_title == "":
            scene_title = title

        scene_config = {
            "title": scene_title,
            "background_color": bg_color,
        }
        with open(os.path.join(scene_dir, "scene_config.json"), "w", encoding="utf-8") as f:
            json.dump(scene_config, f, ensure_ascii=False, indent=2)

        print("[3/3] カードデータ抽出・同音異語マーク付与中...")
        cap = cv2.VideoCapture(video_path)
        total_seg = len(all_segments)
        saved_count = 0
        review_count = 0
        prev_ocr_terms = []
        prev_frame_sig = None

        for i, s in enumerate(all_segments):
            reporter.update_timer()
            cap.set(cv2.CAP_PROP_POS_MSEC, s.start * 1000)
            ret, frame = cap.read()
            if ret:
                card_id = f"{i:06d}"
                card_dir = os.path.join(scene_dir, card_id)
                os.makedirs(card_dir, exist_ok=True)

                # 1. 画像保存 (image.webp)
                img_path = os.path.join(card_dir, "image.webp")
                cv2.imwrite(img_path, frame, [int(cv2.IMWRITE_WEBP_QUALITY), 50])

                # 1.5 直前カード画像との類似度算出
                curr_sig = self.similarity_analyzer.compute_frame_signature(frame)
                before_similarity = self.similarity_analyzer.compute_before_similarity(
                    curr_sig, prev_frame_sig
                )
                prev_frame_sig = curr_sig

                # 2. OCR語彙抽出 & ローリング照合用文字列更新 (最大50文字・新語優先)
                curr_ocr_terms = self.reading_analyzer.extract_ocr_terms(frame)
                rolling_hotwords, rolling_terms = self.reading_analyzer.update_rolling_hotwords(
                    prev_ocr_terms, curr_ocr_terms, max_chars=50
                )
                prev_ocr_terms = rolling_terms

                # 3. 信頼度によらず同音異語・OCR競合・initial_prompt名詞競合を非置換で【⚠️~】化
                raw_text = s.text.strip()
                final_text, review_items, corrects = self.reading_analyzer.mark_review_terms(
                    raw_text, conflict_map, term_counts, rolling_terms, prompt_reading_map
                )
                needs_review = len(review_items) > 0
                if needs_review:
                    review_count += 1

                text_path = os.path.join(card_dir, "text.txt")
                with open(text_path, "w", encoding="utf-8") as f_txt:
                    f_txt.write(final_text)

                # 4. カード設定保存 (card_config.json)
                card_config_path = os.path.join(card_dir, "card_config.json")
                card_config_data = {
                    "id": card_id,
                    "start": round(s.start, 3),
                    "end": round(s.end, 3),
                    "time_str": (
                        f"{reporter.format_timestamp(s.start)} - "
                        f"{reporter.format_timestamp(s.end)}"
                    ),
                    "background_color": "#ffffff",
                    "speaker": speaker_labels[i] if i < len(speaker_labels) else "UNK",
                    "before_similarity": before_similarity,
                    "ocr_hotwords_rolling": rolling_hotwords,
                    "corrects": corrects,
                    "needs_review": needs_review,
                    "avg_logprob": round(getattr(s, "avg_logprob", 0.0), 4),
                    "no_speech_prob": round(getattr(s, "no_speech_prob", 0.0), 4),
                    "compression_ratio": round(getattr(s, "compression_ratio", 0.0), 4),
                }
                if needs_review:
                    card_config_data["raw_text"] = raw_text
                    card_config_data["review_terms"] = review_items

                with open(card_config_path, "w", encoding="utf-8") as f_config:
                    json.dump(card_config_data, f_config, ensure_ascii=False, indent=2)

                saved_count += 1

            sys.stdout.write(
                f"\r      抽出進捗: {i+1:4} / {total_seg} 件 (要確認: {review_count} 件)"
            )
            sys.stdout.flush()

        cap.release()
        print(
            f"\n\n[+] 処理終了！ 出力先: {output_folder} "
            f"(保存カード数: {saved_count}, 要確認件数: {review_count}, "
            f"話者: {','.join(speakers_list) or 'none'})"
        )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", type=str, required=True)
    parser.add_argument("--out", type=str, required=True)
    parser.add_argument("--prompt", type=str, default=None)
    parser.add_argument("--lang", type=str, default="ja")
    parser.add_argument("--model", type=str, default="base")
    parser.add_argument(
        "--vad-filter",
        action="store_true",
        help="有効にするとVAD（音声活動検出）で無音をカットします",
    )
    parser.add_argument(
        "--bg-color",
        type=str,
        default="#ffffff",
        help="config.jsonおよびscene_config.jsonの背景色 (例: #00000000, #ffffff)",
    )
    parser.add_argument(
        "--scene-title",
        type=str,
        default="",
        help="scene title",
    )
    parser.add_argument(
        "--scene-dir-name",
        type=str,
        default="scene_01",
        help="scene dir name",
    )
    parser.add_argument(
        "--no-diarization",
        action="store_true",
        help="話者分離を無効化します",
    )
    parser.add_argument(
        "--num-speakers",
        type=int,
        default=0,
        help="話者数を固定する場合に指定します（0で自動推定）",
    )
    parser.add_argument(
        "--speaker-threshold",
        type=float,
        default=DEFAULT_SPEAKER_THRESHOLD,
        help="階層的クラスタリングのコサイン距離閾値",
    )
    args = parser.parse_args()

    pipeline = CardExtractorPipeline()
    pipeline.extract_cards(
        args.src,
        args.out,
        prompt=args.prompt,
        lang=args.lang,
        model_size=args.model,
        vad_filter=args.vad_filter,
        bg_color=args.bg_color,
        scene_title=args.scene_title,
        scene_dir_name=args.scene_dir_name,
        enable_diarization=not args.no_diarization,
        num_speakers=args.num_speakers,
        speaker_threshold=args.speaker_threshold,
    )


if __name__ == "__main__":
    main()