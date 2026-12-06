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
        self.all_records = []

    def get_html_path(self, page_idx):
        if page_idx == 1:
            return os.path.join(self.output_folder, "index.html")
        return os.path.join(self.html_folder, f"index_{page_idx}.html")

    def update_data_js(self):
        js_path = os.path.join(self.output_folder, "data.js")
        with open(js_path, "w", encoding="utf-8") as f:
            f.write("const allData = "); json.dump(self.all_records, f, ensure_ascii=False); f.write(";")

    def generate_nav_html(self, current_page):
        nav = '<div class="pagination">'
        win = 5 
        start = max(1, current_page - win)
        end = min(self.total_pages, current_page + win)
        to_index_link = "index.html" if current_page == 1 else "../index.html"
        link_prefix = "html/" if current_page == 1 else ""
        if start > 1:
            nav += f'<a href="{to_index_link}" class="page-link">1</a>'
            if start > 2: nav += '<span class="dots">..</span>'
        for i in range(start, end + 1):
            active = 'active' if i == current_page else ''
            target = to_index_link if i == 1 else f"{link_prefix}index_{i}.html"
            nav += f'<a href="{target}" class="page-link {active}">{i}</a>'
        if end < self.total_pages:
            if end < self.total_pages - 1: nav += '<span class="dots">..</span>'
            nav += f'<a href="{link_prefix}index_{self.total_pages}.html" class="page-link">{self.total_pages}</a>'
        nav += '</div>'
        return nav

    def write_page_layout(self, page_idx, new_card_html=""):
        file_path = self.get_html_path(page_idx)
        nav_html = self.generate_nav_html(page_idx)
        is_sub = (page_idx > 1)
        path_prefix = "../" if is_sub else ""
        data_js_path = f"{path_prefix}data.js"

        head = f"""<!DOCTYPE html>
<html lang="ja"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{self.site_title} - P.{page_idx}</title>
<style>
    body {{ font-family: 'Helvetica Neue', Arial, sans-serif; background: #f0f2f5; color: #1c1e21; margin: 0; padding-top: 80px; padding-bottom: 180px; }}
    #main-header {{ position: fixed; top: 0; left: 0; width: 100%; background: rgba(255, 255, 255, 0.98); border-bottom: 1px solid #ddd; z-index: 5000; box-shadow: 0 2px 10px rgba(0,0,0,0.08); display: flex; justify-content: center; align-items: center; padding: 15px 0; transition: transform 0.3s ease; }}
    #main-footer {{ position: fixed; bottom: 0; left: 0; width: 100%; background: rgba(255, 255, 255, 0.98); border-top: 1px solid #ddd; padding: 15px 0; z-index: 6000; display: flex; flex-direction: column; align-items: center; gap: 12px; transition: transform 0.3s ease; }}
    .header-hidden {{ transform: translateY(-100%); }}
    .footer-hidden {{ transform: translateY(100%); }}
    .header-title {{ font-size: 1.2rem; font-weight: bold; color: #1c1e21; }}
    #search-box {{ display: flex; gap: 8px; width: 90%; max-width: 600px; }}
    #search-input {{ flex: 1; padding: 10px 18px; font-size: 1rem; border: 2px solid #ddd; border-radius: 25px; outline: none; }}
    #search-btn {{ padding: 10px 20px; background: #0084ff; color: white; border: none; border-radius: 25px; cursor: pointer; font-weight: bold; }}
    #search-res-info {{ font-size: 0.9rem; color: #0084ff; font-weight: bold; display: none; margin-bottom: 5px; }}
    .container {{ max-width: 1000px; margin: auto; padding: 0 15px; }}
    .card {{ background: #fff; border: 1px solid #ddd; margin-bottom: 25px; display: flex; border-radius: 15px; overflow: hidden; scroll-margin-top: 100px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); }}
    .card.highlight {{ border: 3px solid #0084ff; background: #e7f3ff; }}
    .img-box {{ width: {self.thumb_width}px; min-width: {self.thumb_width}px; cursor: pointer; background: #000; display: flex; align-items: center; }}
    img.thumb {{ width: 100%; height: auto; display: block; }}
    .content {{ padding: 25px; flex: 1; }}
    .timestamp {{ color: #0084ff; font-size: 1.1rem; margin-bottom: 8px; font-weight: bold; font-family: monospace; }}
    .text {{ font-size: 1.6rem; line-height: 1.5; color: #050505; word-break: break-all; }}
    #search-overlay {{ position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: #f0f2f5; z-index: 4000; display: none; overflow-y: auto; padding-top: 80px; }}
    #search-results-container {{ padding-bottom: 200px; }}
    .pagination {{ display: flex; gap: 6px; flex-wrap: wrap; justify-content: center; }}
    .page-link {{ text-decoration: none; color: #333; padding: 8px 12px; border-radius: 8px; background: #fff; border: 1px solid #ddd; font-weight: bold; cursor: pointer; }}
    .page-link.active {{ background: #0084ff; color: #fff; border-color: #0084ff; }}
    #overlay {{ position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.95); display: none; align-items: center; justify-content: center; z-index: 9999; cursor: zoom-out; }}
    #overlay img {{ max-width: 100%; max-height: 100%; object-fit: contain; }}
    @media (max-width: 768px) {{ .card {{ flex-direction: column; }} .img-box {{ width: 100%; }} .text {{ font-size: 2.0rem; }} }}
</style>
<script src="{data_js_path}"></script>
<script>
    let lastScrollY = 0;
    const isSubPage = {'true' if is_sub else 'false'};
    const pathPrefix = isSubPage ? "../" : "";
    
    window.addEventListener('DOMContentLoaded', () => {{
        const params = new URLSearchParams(window.location.search);
        if(params.has('q')) renderSearch(params.get('q'), parseInt(params.get('sp')) || 1, true);
        const hash = window.location.hash;
        if(hash) setTimeout(() => {{
            const el = document.querySelector(hash);
            if(el) {{ el.classList.add('highlight'); el.scrollIntoView({{behavior: 'smooth', block: 'center'}}); }}
        }}, 400);
    }});

    // 履歴の戻るボタンをハンドリング
    window.addEventListener('popstate', (e) => {{
        if (e.state && e.state.type === 'search') {{
            renderSearch(e.state.query, e.state.sp || 1, true);
        }} else {{
            closeSearchUI();
        }}
    }});

    function doSearch() {{
        const q = document.getElementById('search-input').value.trim();
        if(!q) return;
        const url = new URL(window.location.href);
        url.searchParams.set('q', q); url.searchParams.set('sp', '1');
        history.pushState({{type: 'search', query: q, sp: 1}}, "", url);
        renderSearch(q, 1);
    }}

    function closeSearchUI() {{
        document.getElementById('search-overlay').style.display = 'none';
        document.body.style.overflow = 'auto';
        document.getElementById('search-res-info').style.display = 'none';
        // URLから検索クエリを消す（任意）
        const url = new URL(window.location.href);
        url.searchParams.delete('q'); url.searchParams.delete('sp');
        history.replaceState(null, "", url);
    }}

    function renderSearch(query, page, isPopState = false) {{
        const overlay = document.getElementById('search-overlay');
        const container = document.getElementById('search-results-container');
        const infoEl = document.getElementById('search-res-info');
        if (typeof allData === 'undefined') return;

        const hits = allData.filter(d => d.text.toLowerCase().includes(query.toLowerCase()));
        infoEl.innerText = '「' + query + '」の結果: ' + hits.length + '件';
        infoEl.style.display = 'block';

        const perPage = 15;
        const startIdx = (page - 1) * perPage;
        const pagedHits = hits.slice(startIdx, startIdx + perPage);

        container.innerHTML = "";
        const regex = new RegExp(`(${{query}})`, 'gi');
        pagedHits.forEach(d => {{
            const hText = d.text.replace(regex, '<b style="color:#0084ff">$1</b>');
            const target = (d.page === 1 ? pathPrefix + "index.html" : pathPrefix + "html/index_" + d.page + ".html") + "#card-" + d.id;
            container.innerHTML += `<div class="card" style="cursor:pointer" onclick="location.href='${{target}}'"><div class="img-box"><img src="${{pathPrefix + d.img}}" class="thumb"></div><div class="content"><div class="timestamp">PAGE ${{d.page}} | ${{d.time}}</div><div class="text">${{hText}}</div></div></div>`;
        }});
        
        overlay.style.display = 'block'; 
        document.body.style.overflow = 'hidden';
    }}

    function handleScroll() {{
        const isOverlay = document.getElementById('search-overlay').style.display === 'block';
        const target = isOverlay ? document.getElementById('search-overlay') : document.documentElement;
        const header = document.getElementById('main-header');
        const footer = document.getElementById('main-footer');
        const curY = isOverlay ? target.scrollTop : window.scrollY;
        const diff = curY - lastScrollY;
        if (curY > 50) {{
            if (diff > 0) {{ footer.classList.add('footer-hidden'); header.classList.remove('header-hidden'); }}
            else if (diff < 0) {{ header.classList.add('header-hidden'); footer.classList.remove('footer-hidden'); }}
        }} else {{ header.classList.remove('header-hidden'); footer.classList.remove('footer-hidden'); }}
        lastScrollY = curY;
    }}
    window.addEventListener('scroll', handleScroll, true);
    function openFull(src) {{ document.getElementById('fullImg').src = src; document.getElementById('overlay').style.display = 'flex'; document.body.style.overflow = 'hidden'; }}
    function closeFull() {{ document.getElementById('overlay').style.display = 'none'; document.body.style.overflow = 'auto'; }}
</script>
</head><body>
<div id="overlay" onclick="closeFull()"><img id="fullImg" src=""></div>
<div id="search-overlay"><div id="search-results-container" class="container"></div></div>
<header id="main-header"><div class="header-title">{self.site_title}</div></header>
<div class="container" id="log-container">"""

        footer = f"""</div>
<footer id="main-footer">
    <div id="search-res-info"></div>
    <div id="search-box">
        <input type="text" id="search-input" placeholder="ログを検索..." onkeypress="if(event.key==='Enter') doSearch()">
        <button id="search-btn" onclick="doSearch()">検索</button>
    </div>
    {nav_html}
</footer>
</body></html>"""

        if not os.path.exists(file_path):
            with open(file_path, "w", encoding="utf-8") as f:
                f.write(head + new_card_html + footer)
        else:
            with open(file_path, "r", encoding="utf-8") as f:
                old = f.read()
            parts = old.split('<div class="container" id="log-container">')
            content_part = parts[1].split('</div>\n<footer')[0]
            with open(file_path, "w", encoding="utf-8") as f:
                f.write(head + content_part + new_card_html + footer)

    def update_all_navigation(self):
        self.update_data_js()
        for p in range(1, self.total_pages + 1):
            self.write_page_layout(p, "")

    def video_capturer(self):
        while self.is_running:
            t_start = time.time()
            try:
                screenshot = pyautogui.screenshot()
                frame = cv2.cvtColor(np.array(screenshot), cv2.COLOR_RGB2BGR)
                self.frame_cache.append((time.time(), frame))
            except: pass
            time.sleep(max(0, (1.0 / self.fps) - (time.time() - t_start)))

    def audio_processor(self):
        CHUNK, RATE, CHANNELS, TARGET_RATE = 1024, 48000, 2, 16000
        p = pyaudio.PyAudio()
        try:
            stream = p.open(format=pyaudio.paInt16, channels=CHANNELS, rate=RATE, input=True, frames_per_buffer=CHUNK)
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
            
            segments, _ = self.model.transcribe(audio_np, initial_prompt=self.prompt, language=self.lang)

            for s in segments:
                if not s.text.strip(): continue
                target_time = audio_start_time + s.start
                elapsed = max(0, target_time - self.start_time)
                
                page_idx = math.ceil(elapsed / 300) if elapsed > 0 else 1
                needs_all_update = (page_idx > self.total_pages)
                if needs_all_update: self.total_pages = page_idx

                best_frame = None
                min_diff = float('inf')
                for f_time, f_img in list(self.frame_cache):
                    diff = abs(f_time - target_time)
                    if diff < min_diff: min_diff = diff; best_frame = f_img
               
                if best_frame is not None:
                    thumb_fn = f"thumb_{idx:04d}.webp"
                    full_fn = f"full_{idx:04d}.webp"
                    h, w = best_frame.shape[:2]
                    
                    # --- サムネイル保存 ---
                    thumb_size = (self.thumb_width, int(h * (self.thumb_width / w)))
                    thumb = cv2.resize(best_frame, thumb_size, interpolation=cv2.INTER_AREA)
                    cv2.imwrite(os.path.join(self.img_folder, thumb_fn), thumb, [int(cv2.IMWRITE_WEBP_QUALITY), 80])
                    
                    # --- Full画像のリサイズと保存 (ここを修正) ---
                    # 横幅を1280pxに制限（元のサイズが1280以下の場合はそのまま）
                    limit_full_width = 1280
                    if w > limit_full_width:
                        full_size = (limit_full_width, int(h * (limit_full_width / w)))
                        full_img = cv2.resize(best_frame, full_size, interpolation=cv2.INTER_AREA)
                    else:
                        full_img = best_frame
                    
                    # WebP Quality 40程度でも、実写やスクリーンショットなら肉眼ではかなり綺麗に見えます
                    cv2.imwrite(os.path.join(self.img_folder, full_fn), full_img, [int(cv2.IMWRITE_WEBP_QUALITY), 30])
                    
                    self.all_records.append({
                        "id": f"{idx:04d}", 
                        "page": page_idx, 
                        "time": format_seconds_to_hms(elapsed), 
                        "text": s.text.strip(), 
                        "img": f"img/{thumb_fn}"
                    })

                    img_rel = "img/" if page_idx == 1 else "../img/"
                    card_id = f"card-{idx:04d}"
                    card_html = f"""
                    <div class="card" id="{card_id}">
                        <div class="img-box" onclick="openFull('{img_rel}{full_fn}')">
                            <img src="{img_rel}{thumb_fn}" class="thumb">
                        </div>
                        <div class="content">
                            <div class="timestamp">{format_seconds_to_hms(elapsed)}</div>
                            <div class="text">{format_text(s.text.strip())}</div>
                        </div>
                    </div>"""
                    
                    self.write_page_layout(page_idx, card_html)
                    if needs_all_update: self.update_all_navigation()
                    else: self.update_data_js()
                    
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