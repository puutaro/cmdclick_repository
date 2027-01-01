import shutil
import subprocess

import numpy as np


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