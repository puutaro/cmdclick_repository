import pyaudio
import numpy as np

p = pyaudio.PyAudio()
stream = p.open(format=pyaudio.paInt16, channels=2, rate=48000, input=True, frames_per_buffer=1024)

print("音声を監視中... 何か音を鳴らしてください（Ctrl+Cで終了）")
try:
    while True:
        data = np.frombuffer(stream.read(1024), dtype=np.int16)
        peak = np.abs(data).max()
        if peak > 500: print(f"音を検知！ Level: {peak}")
except:
    stream.stop_stream(); p.terminate()