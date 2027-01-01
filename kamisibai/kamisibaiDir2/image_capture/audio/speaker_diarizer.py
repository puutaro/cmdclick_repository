import os

import numpy as np

from audio.audio_preprocessor import AudioPreprocessor
from const.constants import DEFAULT_SPEAKER_THRESHOLD, MIN_EMBEDDING_DURATION_SEC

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

try:
    from scipy.cluster.hierarchy import fcluster, linkage
    from scipy.spatial.distance import pdist

    SCIPY_CLUSTER_AVAILABLE = True
except Exception:
    SCIPY_CLUSTER_AVAILABLE = False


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