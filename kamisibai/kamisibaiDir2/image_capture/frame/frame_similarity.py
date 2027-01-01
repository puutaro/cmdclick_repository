import cv2
import numpy as np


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