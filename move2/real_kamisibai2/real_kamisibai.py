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
from collections import deque
from faster_whisper import WhisperModel
import scipy.signal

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

class LiveSyncStoryboarder:
    def __init__(self, args):
        self.output_folder = args.out
        self.thumb_width = args.width
        self.prompt = args.prompt
        self.lang = args.lang
        self.model_size = args.model
        self.interval = args.interval
        self.site_title = args.title
        
        # モニターデバイスの設定
        MONITOR_NAME = "alsa_output.usb-Generic_AB13X_USB_Audio_20210926172016-00.analog-stereo.monitor"
        os.environ["PULSE_SOURCE"] = MONITOR_NAME
        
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
        
    def get_html_path(self, page_idx):
        if page_idx == 1:
            return os.path.join(self.output_folder, "index.html")
        return os.path.join(self.html_folder, f"index_{page_idx}.html")

    def generate_nav_html(self, current_page):
        nav_html = '<div class="pagination">'
        range_size = 5
        start_p = max(1, current_page - range_size)
        end_p = min(self.total_pages, current_page + range_size)
        
        link_to_index = "index.html" if current_page == 1 else "../index.html"
        link_prefix = "html/" if current_page == 1 else ""

        if start_p > 1:
            nav_html += f'<a href="{link_to_index}" class="page-link">1</a><span class="dots">..</span>'

        for i in range(start_p, end_p + 1):
            active = 'active' if i == current_page else ''
            if i == 1: target = link_to_index
            else: target = f"{link_prefix}index_{i}.html"
            nav_html += f'<a href="{target}" class="page-link {active}">{i}</a>'
        
        if end_p < self.total_pages:
            nav_html += f'<span class="dots">..</span><a href="{link_prefix}index_{self.total_pages}.html" class="page-link">{self.total_pages}</a>'
        nav_html += '</div>'
        return nav_html

    def write_page_layout(self, page_idx, content_html=""):
        file_path = self.get_html_path(page_idx)
        nav_html = self.generate_nav_html(page_idx)
        
        # 既に中身がある場合は、既存のコンテンツを保持してナビゲーションだけ更新する仕組みが必要
        # ここでは簡易化のため、ヘッダー・フッターを常に最新の状態にするテンプレートを定義
        
        head = f"""<!DOCTYPE html>
<html lang="ja"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{self.site_title} - P.{page_idx}</title>
<style>
    body {{ font-family: sans-serif; background: #f0f2f5; margin: 0; padding-top: 100px; padding-bottom: 120px; }}
    #main-header, #main-footer {{ position: fixed; left: 0; width: 100%; background: rgba(255, 255, 255, 0.98); transition: transform 0.3s ease; z-index: 1000; display: flex; align-items: center; justify-content: center; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }}
    #main-header {{ top: 0; height: 80px; font-size: 2rem; font-weight: bold; }}
    #main-footer {{ bottom: 0; min-height: 80px; padding: 10px 0; }}
    .header-hidden {{ transform: translateY(-100%); }}
    .footer-hidden {{ transform: translateY(100%); }}
    .container {{ max-width: 900px; margin: auto; padding: 0 15px; }}
    .card {{ background: #fff; border: 1px solid #ddd; margin-bottom: 20px; display: flex; border-radius: 12px; overflow: hidden; }}
    .img-box {{ width: {self.thumb_width}px; min-width: {self.thumb_width}px; background: #000; }}
    img {{ width: 100%; height: auto; }}
    .content {{ padding: 20px; flex: 1; }}
    .timestamp {{ color: #0084ff; font-weight: bold; font-family: monospace; }}
    .text {{ font-size: 1.5rem; line-height: 1.5; color: #050505; }}
    .pagination {{ display: flex; gap: 5px; justify-content: center; }}
    .page-link {{ text-decoration: none; color: #333; padding: 10px 15px; border-radius: 5px; background: #fff; border: 1px solid #ccc; }}
    .page-link.active {{ background: #0084ff; color: #fff; }}
</style>
<script>
    let lastScrollY = window.scrollY;
    window.addEventListener('scroll', () => {{
        const header = document.getElementById('main-header');
        const footer = document.getElementById('main-footer');
        const currentScrollY = window.scrollY;
        // 下スクロール時：フッターを隠す / 上スクロール時：ヘッダーを隠す
        if (currentScrollY > lastScrollY) {{
            footer.classList.add('footer-hidden'); 
            header.classList.remove('header-hidden');
        }} else {{
            header.classList.add('header-hidden');
            footer.classList.remove('footer-hidden');
        }}
        if (currentScrollY <= 5) {{ header.classList.remove('header-hidden'); footer.classList.remove('footer-hidden'); }}
        lastScrollY = currentScrollY;
    }});
</script>
</head><body>
<header id="main-header">{self.site_title}</header>
<div class="container" id="log-container">"""

        # ファイルがなければ作成、あれば中身を維持しつつ更新（実運用では履歴をメモリに持つのが安全）
        if not os.path.exists(file_path):
            with open(file_path, "w", encoding="utf-8") as f:
                f.write(head + content_html + f"</div><footer id='main-footer'>{nav_html}</footer></body></html>")
        else:
            # 既存のコンテンツ部分だけ抽出して再構築（簡易版）
            with open(file_path, "r", encoding="utf-8") as f:
                old = f.read()
            body_parts = old.split('<div class="container" id="log-container">')
            content_part = body_parts[1].split('</div><footer')[0]
            with open(file_path, "w", encoding="utf-8") as f:
                f.write(head + content_part + content_html + f"</div><footer id='main-footer'>{nav_html}</footer></body></html>")

    def update_all_navigation(self):
        # ページが増えた際、全HTMLのフッター（ナビゲーション）を書き換える
        for p in range(1, self.total_pages + 1):
            self.write_page_layout(p, "")

    def video_capturer(self):
        while self.is_running:
            t_start = time.time()
            screenshot = pyautogui.screenshot()
            frame = cv2.cvtColor(np.array(screenshot), cv2.COLOR_RGB2BGR)
            self.frame_cache.append((time.time(), frame))
            time.sleep(max(0, (1.0 / self.fps) - (time.time() - t_start)))

    def audio_processor(self):
        CHUNK, RATE, CHANNELS, TARGET_RATE = 1024, 48000, 2, 16000
        p = pyaudio.PyAudio()
        try:
            stream = p.open(format=pyaudio.paInt16, channels=CHANNELS, rate=RATE, input=True, frames_per_buffer=CHUNK)
            stream.start_stream()
        except: self.is_running = False; return

        idx = 0
        while self.is_running:
            if self.limit_seconds and (time.time() - self.start_time) >= self.limit_seconds: break
            
            audio_start_time = time.time()
            frames = []
            for _ in range(int(RATE / CHUNK * self.interval)):
                if not self.is_running: break
                frames.append(stream.read(CHUNK, exception_on_overflow=False))
            
            audio_data = np.frombuffer(b''.join(frames), dtype=np.int16)
            if np.abs(audio_data).max() < 150: continue

            audio_mono = audio_data.reshape(-1, 2).mean(axis=1)
            audio_resampled = scipy.signal.resample(audio_mono, int(len(audio_mono) * TARGET_RATE / RATE))
            audio_np = audio_resampled.astype(np.float32) / 32768.0
            
            segments, _ = self.model.transcribe(audio_np, initial_prompt=self.prompt, language=self.lang)

            for s in segments:
                if not s.text.strip(): continue
                target_time = audio_start_time + s.start
                elapsed = max(0, target_time - self.start_time)
                
                # ページ番号の計算 (5分 = 300秒)
                page_idx = math.ceil(elapsed / 300) if elapsed > 0 else 1
                if page_idx > self.total_pages:
                    self.total_pages = page_idx
                    self.update_all_navigation()

                # 画像マッチング
                best_frame = None
                min_diff = float('inf')
                for f_time, f_img in list(self.frame_cache):
                    diff = abs(f_time - target_time)
                    if diff < min_diff: min_diff = diff; best_frame = f_img
                
                if best_frame is not None:
                    img_fn = f"thumb_{idx:04d}.jpg"
                    h, w = best_frame.shape[:2]
                    thumb = cv2.resize(best_frame, (self.thumb_width, int(h*(self.thumb_width/w))), interpolation=cv2.INTER_AREA)
                    cv2.imwrite(os.path.join(self.img_folder, img_fn), thumb)
                    
                    # カードHTMLの作成
                    img_rel = "img/" if page_idx == 1 else "../img/"
                    card_html = f"""
                    <div class="card">
                        <div class="img-box"><img src="{img_rel}{img_fn}"></div>
                        <div class="content">
                            <div class="timestamp">{format_seconds_to_hms(elapsed)}</div>
                            <div class="text">{format_text(s.text.strip())}</div>
                        </div>
                    </div>"""
                    self.write_page_layout(page_idx, card_html)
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