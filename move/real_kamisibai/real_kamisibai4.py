import os
import cv2
import argparse
import sys
import re
import numpy as np
import pyautogui
import pyaudio
import threading
import time
import math
import json
from collections import deque
from faster_whisper import WhisperModel
import scipy.signal
from types import SimpleNamespace  # ★属性アクセス可能なオブジェクトを作るために追加
from html_libs.save_html_page import save_html_page

def format_text(text):
    if len(text) <= 10: return text
    return re.sub(r'([。、！？])', r'\1<br>', text)

def format_seconds_to_hms(seconds):
    h = int(seconds // 3600)
    m = int((seconds % 3600) // 60)
    s = int(seconds % 60)
    return f"{h:02d}:{m:02d}:{s:02d}"

def hms_to_seconds(hms_str):
    try:
        parts = hms_str.split(':')
        return int(parts[0]) * 3600 + int(parts[1]) * 60 + int(parts[2])
    except:
        return 0


# =====================================================================
# クラス側（データ供給側）の調整
# =====================================================================
class LiveSyncStoryboarder:
    def __init__(self, args):
        self.output_folder = args.out
        self.thumb_width = args.width
        self.prompt = args.prompt
        self.lang = args.lang
        self.model_size = args.model
        self.interval = args.interval
        self.site_title = args.title
        self.vad_filter = args.vad_filter
        
        print(f"指定されたオーディオソース: {args.audio_src}")
        print(f"vad_filter: {self.vad_filter}")
        # モニターデバイスの設定
        os.environ["PULSE_SOURCE"] = args.audio_src
        
        self.start_time = time.time()
        self.limit_seconds = hms_to_seconds(args.duration) if args.duration else None
        
        self.img_folder = os.path.join(self.output_folder, "img")
        self.html_folder = os.path.join(self.output_folder, "html")
        os.makedirs(self.img_folder, exist_ok=True)
        os.makedirs(self.html_folder, exist_ok=True)

        print(f"[*] Whisperモデル読み込み中... ({self.model_size})")
        self.model = WhisperModel(self.model_size, device="cpu", compute_type="int8")
        
        self.fps = 10
        self.frame_cache = deque(maxlen=self.fps * 20) 
        self.is_running = True
        self.total_pages = 1
        
        # 一元管理用データ
        # 各要素: (一連のidx, 内部データ辞書, full_fn)
        self.master_records = []

    def update_data_js(self):
        js_path = os.path.join(self.output_folder, "data.js")
        all_data = [r for _, r, _ in self.master_records]
        with open(js_path, "w", encoding="utf-8") as f:
            f.write("const allData = "); json.dump(all_data, f, ensure_ascii=False); f.write(";")

    def refresh_html_outputs(self):
        """蓄積された全レコードから、save_html_page が求めるオブジェクト構造に変換して渡す"""
        if not self.master_records:
            return

        self.update_data_js()

        for p in range(1, self.total_pages + 1):
            # 該当ページに属するアイテムを抽出
            page_items = [item for item in self.master_records if item[1]["page"] == p]
            if not page_items:
                continue

            # ★ ここがポイント：
            # save_html_pageが求める segments_chunk = [(idx, s, full_fn), ...] のうち、
            # s に対して .text, .start, .end でアクセスできるように SimpleNamespace でラップする
            segments_chunk_for_html = []
            for idx, r, full_fn in page_items:
                # time文字列（"00:05:12"など）から秒数を雑に逆算（あるいはrにstart/endを直接持たせてもよい）
                # ここでは安全のために、元のs.start/s.endに相当する値を格納
                s_mock = SimpleNamespace(
                    text=r["text"],
                    start=r["_start_seconds"],
                    end=r["_end_seconds"]
                )
                segments_chunk_for_html.append((idx, s_mock, full_fn))

            # 一切修正していない save_html_page を呼び出す
            save_html_page(p, self.total_pages, segments_chunk_for_html, self.output_folder, self.site_title)

    def video_capturer(self):
        while self.is_running:
            t_start = time.time()
            try:
                screenshot = pyautogui.screenshot()
                frame = cv2.cvtColor(np.array(screenshot), cv2.COLOR_RGB2BGR)
                self.frame_cache.append((time.time(), frame))
            except Exception as e:
                print(f"[!] スクリーンショット取得失敗: {e}", flush=True)
            time.sleep(max(0, (1.0 / self.fps) - (time.time() - t_start)))

    def audio_processor(self):
        CHUNK, RATE, CHANNELS, TARGET_RATE = 1024, 48000, 2, 16000
        p = pyaudio.PyAudio()
        try:
            stream = p.open(
                format=pyaudio.paInt16, 
                channels=CHANNELS, 
                rate=RATE, 
                input=True, 
                # input_device_index=9,
                frames_per_buffer=CHUNK)
            stream.start_stream()
        except: 
            print("[!] オーディオデバイスが開けませんでした。")
            self.is_running = False; return

        print("[*] ライブログ記録開始...")
        idx = 0
        while self.is_running:
            if self.limit_seconds and (time.time() - self.start_time) >= self.limit_seconds: break
            
            audio_start_time = time.time()
            frames = []
            for _ in range(int(RATE / CHUNK * self.interval)):
                if not self.is_running: break
                try: frames.append(stream.read(CHUNK, exception_on_overflow=False))
                except: pass
            
            if not frames: continue
            audio_data = np.frombuffer(b''.join(frames), dtype=np.int16)
            if np.abs(audio_data).max() < 150: continue

            audio_mono = audio_data.reshape(-1, 2).mean(axis=1)
            audio_resampled = scipy.signal.resample(audio_mono, int(len(audio_mono) * TARGET_RATE / RATE))
            audio_np = audio_resampled.astype(np.float32) / 32768.0
            
            segments, _ = self.model.transcribe(
                audio_np,
                initial_prompt=self.prompt,
                language=self.lang,
                vad_filter=self.vad_filter,
                )

            for s in segments:
                if not s.text.strip(): continue
                target_time = audio_start_time + s.start
                elapsed = max(0, target_time - self.start_time)
                
                page_idx = math.ceil(elapsed / 300) if elapsed > 0 else 1
                if page_idx > self.total_pages: 
                    self.total_pages = page_idx

                best_frame = None
                min_diff = float('inf')
                for f_time, f_img in list(self.frame_cache):
                    diff = abs(f_time - target_time)
                    if diff < min_diff: min_diff = diff; best_frame = f_img
               
                if best_frame is not None:
                    thumb_fn = f"thumb_{idx:04d}.webp"
                    full_fn = f"full_{idx:04d}.webp"
                    h, w = best_frame.shape[:2]
                    
                    # サムネイル保存
                    thumb_size = (self.thumb_width, int(h * (self.thumb_width / w)))
                    thumb = cv2.resize(best_frame, thumb_size, interpolation=cv2.INTER_AREA)
                    cv2.imwrite(os.path.join(self.img_folder, thumb_fn), thumb, [int(cv2.IMWRITE_WEBP_QUALITY), 80])
                    
                    # Full画像保存 (横幅1280制限)
                    limit_full_width = 1280
                    if w > limit_full_width:
                        full_size = (limit_full_width, int(h * (limit_full_width / w)))
                        full_img = cv2.resize(best_frame, full_size, interpolation=cv2.INTER_AREA)
                    else:
                        full_img = best_frame
                    cv2.imwrite(os.path.join(self.img_folder, full_fn), full_img, [int(cv2.IMWRITE_WEBP_QUALITY), 30])
                    
                    # data.js に吐き出す用の標準の辞書データを作成
                    record_dict = {
                        "id": f"{idx:04d}", 
                        "page": page_idx, 
                        "time": format_seconds_to_hms(elapsed), 
                        "text": s.text.strip(), 
                        "img": f"img/{thumb_fn}",
                        # クラス内部での復元用（先頭にアンダースコアを付与してdata.jsに影響を及ぼさない形に）
                        "_start_seconds": elapsed,
                        "_end_seconds": elapsed + (s.end - s.start)
                    }
                    
                    self.master_records.append((idx, record_dict, full_fn))

                    # 変換ロジックを挟んだリフレッシュ関数を実行
                    self.refresh_html_outputs()
                    
                    print(f"[{format_seconds_to_hms(elapsed)}] P.{page_idx}: {s.text}")
                    idx += 1

        stream.stop_stream(); stream.close(); p.terminate()

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--out', required=True)
    parser.add_argument('--width', type=int, default=384)
    parser.add_argument('--duration', default=None)
    parser.add_argument('--prompt', default=None)
    parser.add_argument('--lang', default="ja")
    parser.add_argument('--model', default="large-v3-turbo")
    parser.add_argument('--interval', type=int, default=5)
    parser.add_argument('--title', default="Live Stream Log")
    # MONITOR_NAME = "alsa_output.usb-Generic_AB13X_USB_Audio_20210926172016-00.analog-stereo.monitor"
    parser.add_argument('--audio-src', required=True)
    parser.add_argument('--vad-filter', action='store_true', help='有効にするとVAD（音声活動検出）で無音をカットします')
    args = parser.parse_args()

    app = LiveSyncStoryboarder(args)
    threading.Thread(target=app.video_capturer, daemon=True).start()
    t_audio = threading.Thread(target=app.audio_processor)
    t_audio.start()
    
    try:
        while t_audio.is_alive(): time.sleep(1)
    except KeyboardInterrupt:
        app.is_running = False
    t_audio.join()

if __name__ == "__main__":
    main()
