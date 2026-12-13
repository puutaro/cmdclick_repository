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
# ★ ご提示いただいた save_html_page (一切修正していません)
# =====================================================================
def save_html_page(page_idx, total_pages, segments_chunk, output_folder, display_title):
    html_folder = os.path.join(output_folder, "html")
    if page_idx == 1:
        file_path = os.path.join(output_folder, "index.html")
        img_rel_path = "img/"
        data_js_path = "data.js"
        link_prefix = "html/"
        to_index_link = "index.html"
    else:
        file_path = os.path.join(html_folder, f"index_{page_idx}.html")
        img_rel_path = "../img/"
        data_js_path = "../data.js"
        link_prefix = ""
        to_index_link = "../index.html"

    def generate_nav(current, total):
        nav = '<div class="pagination">'
        win = 5 
        start = max(1, current - win)
        end = min(total, current + win)
        if start > 1:
            nav += f'<a href="{to_index_link}" class="page-link">1</a>'
            if start > 2: nav += '<span class="dots">..</span>'
        for i in range(start, end + 1):
            active = 'active' if i == current else ''
            target = to_index_link if i == 1 else f"{link_prefix}index_{i}.html"
            nav += f'<a href="{target}" class="page-link {active}">{i}</a>'
        if end < total:
            if end < total - 1: nav += '<span class="dots">..</span>'
            nav += f'<a href="{link_prefix}index_{total}.html" class="page-link">{total}</a>'
        nav += '</div>'
        return nav

    nav_html = generate_nav(page_idx, total_pages)

    def _internal_format(text):
        return text.replace("\\n", "<br>").replace("\n", "<br>")

    html_content = f"""
    <!DOCTYPE html>
    <html lang="ja"><head><meta charset="utf-8">
    <meta id="viewport" name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>{display_title} - P.{page_idx}</title>
    <style>
        body {{ font-family: 'Helvetica Neue', Arial, sans-serif; background: #f0f2f5; color: #1c1e21; margin: 0; padding-top: 80px; padding-bottom: 120px; overflow-x: hidden; }}
        #main-header {{ position: fixed; top: 0; left: 0; width: 100%; background: rgba(255, 255, 255, 0.98); border-bottom: 1px solid #ddd; z-index: 5000; box-shadow: 0 2px 10px rgba(0,0,0,0.08); display: flex; justify-content: center; align-items: center; padding: 15px 0; transition: transform 0.3s ease; }}
        #main-footer {{ position: fixed; bottom: 0; left: 0; width: 100%; background: rgba(255, 255, 255, 0.98); border-top: solid 1px #ddd; padding: 15px 0; z-index: 6000; display: flex; flex-direction: column; align-items: center; gap: 12px; transition: all 0.3s ease; }}
        
        .header-title {{ font-size: 1.2rem; font-weight: bold; color: #1c1e21; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 90%; }}
        
        #search-box {{ display: flex; flex-direction: column; width: 95%; max-width: 800px; transition: all 0.3s; z-index: 8001; position: relative; }}
        
        #search-input {{ 
            width: 100%;
            box-sizing: border-box;
            padding: 15px 25px; 
            font-size: 1.5rem;
            border: 3px solid #ddd; 
            border-radius: 40px 40px 0 0; 
            outline: none; 
            background: #fff;
            -webkit-appearance: none;
            transition: border-color 0.2s, box-shadow 0.2s;
        }}

        #suggest-list {{
            position: absolute;
            top: 100%;
            left: 0;
            width: 100%;
            background: #fff;
            border-radius: 0 0 20px 20px;
            box-shadow: 0 10px 20px rgba(0,0,0,0.15);
            display: none;
            flex-direction: column;
            overflow: hidden;
            z-index: 9000;
            border: 3px solid #ddd;
            border-top: none;
            margin-top: -3px;
            box-sizing: border-box;
        }}
        body.typing-mode #suggest-list {{ display: flex; }}
        


        .suggest-item {{ 
            padding: 15px 25px; 
            font-size: 1.3rem; 
            border-bottom: 1px solid #eee;
            cursor: pointer;
            color: #1c1e21;
            display: flex;
            align-items: center;
            background: #fff;
            transition: transform 0.1s ease-out, background-color 0.2s;
            -webkit-tap-highlight-color: transparent !important;
            outline: none !important;
            user-select: none;
            cursor: pointer;
        }}
        /* 押した瞬間の動き（スケールダウン） */
        .suggest-item:active {{
            transform: scale(1.03);
            background-color: #e7f3ff !important; /* 軽く色を変える程度に留める */
        }}

        .suggest-item:last-child {{ border-bottom: none; }}
        .suggest-item:hover, .suggest-item.selected {{ background: #f0f2f5; }}
        .suggest-item.selected {{ border-left: 6px solid #0084ff; background: #e7f3ff; }}
        .suggest-item::before {{ content: '🔍'; margin-right: 15px; opacity: 0.5; }}

        body.typing-mode #main-footer {{ 
            background: rgba(0, 0, 0, 0.95); 
            height: 100%; 
            top: 0; 
            justify-content: flex-start;
            padding-top: 60px; 
            border: none;
            z-index: 8000;
        }}
        body.typing-mode #search-box {{ transform: none; width: 90%; max-width: 800px; }}
        body.typing-mode #search-input {{ border-color: #0084ff; box-shadow: 0 0 25px rgba(0,132,255,0.4); }}
        body.typing-mode #suggest-list {{ border-color: #0084ff; }}
        body.typing-mode #main-footer .pagination {{ display: none !important; }}

        .container {{ max-width: 1000px; margin: auto; padding: 0 15px; }}
        
        /* カード基本スタイル */
        .card {{ 
            background: #fff; 
            border: 1px solid #ddd; 
            margin-bottom: 25px; 
            display: flex; 
            border-radius: 15px; 
            overflow: hidden; 
            scroll-margin-top: 100px; 
            box-shadow: 0 2px 8px rgba(0,0,0,0.05); 
            transition: all 0.3s ease;
            /* --- タップ時の「青」を徹底排除 --- */
            -webkit-tap-highlight-color: rgba(0,0,0,0) !important; /* 透明を強制 */
            -webkit-focus-ring-color: rgba(0,0,0,0) !important;    /* フォーカスリングを透明化 */
        }}

        /* ★ 検索から遷移してきたターゲットカードの強調表示 */
        .card:target {{
            border: 3px solid #0084ff;
            box-shadow: 0 0 20px rgba(0, 132, 255, 0.5);
            transform: scale(1.02);
        }}

        /* カードに「押した感」を出す設定 */
        #search-results-container .card {{
            /* 既存のプロパティに transition があることを確認 */
            transition: all 0.2s ease-out; 
            user-select: none; /* テキスト選択を防止してクリック感を優先 */
            -webkit-tap-highlight-color: transparent; /* タップ時の青枠を消す */
        }}

        /* 押している間（クリック/タップ中） */
        #search-results-container .card:active {{
            transform: scale(1.03) !important; /* 強制的にスケールダウン */
            box-shadow: 0 1px 4px rgba(0,0,0,0.1); /* 影を薄くして物理的な沈み込みを表現 */
        }}

        .img-box {{ flex: 0 0 45%; cursor: pointer; background: #000; display: flex; align-items: center; -webkit-tap-highlight-color: transparent; /* これを追加 */}}
        img.thumb {{ width: 100%; height: auto; display: block; }}
        .content {{ padding: 25px; flex: 1; }}
        .timestamp {{ color: #0084ff; font-size: 1.1rem; margin-bottom: 8px; font-weight: bold; font-family: monospace; }}
        .text {{ font-size: 1.6rem; line-height: 1.5; color: #050505; word-break: break-all; }}
        
        #search-overlay {{ position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 9000; display: none; justify-content: center; }}
        #search-dialog {{ background: #f0f2f5; width: 100%; max-width: 1000px; height: 100%; display: flex; flex-direction: column; }}
        #search-results-container {{ flex: 1; overflow-y: auto; padding: 20px; }}
        #search-footer-internal {{ background: #fff; border-top: 1px solid #ddd; display: flex; flex-direction: column; align-items: center; padding: 15px 10px; gap: 10px; flex-shrink: 0; }}
        #search-res-count {{ font-weight: bold; color: #0084ff; }}
        
        .pagination {{ display: flex; gap: 6px; flex-wrap: wrap; justify-content: center; align-items: center; }}
        .page-link {{ text-decoration: none; color: #333; padding: 8px 12px; border-radius: 8px; background: #fff; border: 1px solid #ddd; font-weight: bold; cursor: pointer; min-width: 35px; text-align: center; font-size: 0.9rem; }}
        .page-link.active {{ background: #0084ff; color: #fff; border-color: #0084ff; }}
        
        #overlay {{ position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.95); display: none; align-items: center; justify-content: center; z-index: 9999; cursor: zoom-out; overflow: auto; }}
        #overlay img {{ max-width: 100%; max-height: 100%; object-fit: contain; margin: auto; }}
        .dots {{
            padding: 8px 12px;
            color: #888;
            font-weight: bold;
        }}
        
        @media (max-width: 768px) {{ 
            body {{ padding-top: 70px; padding-bottom: 160px; }}
            .card {{ flex-direction: column; }} 
            .text {{ font-size: 2.0rem; }}
        }}
    </style>
    <script src="{data_js_path}"></script>
    <script>
        let lastScrollY = 0;
        let currentSuggestIndex = -1;
        const pathPrefix = window.location.pathname.includes('/html/') ? "../" : "";

        const STORAGE_KEY = (() => {{
            let p = window.location.pathname;
            let base = p.substring(0, p.lastIndexOf('/'));
            if (base.endsWith('/html')) {{
                base = base.substring(0, base.lastIndexOf('/html'));
            }}
            return 'search_history_' + (base || 'root');
        }})();

        function getHistory() {{
            try {{
                const data = localStorage.getItem(STORAGE_KEY);
                return data ? JSON.parse(data) : [];
            }} catch(e) {{ return []; }}
        }}

        function saveHistory(query) {{
            if (!query || query.length < 1) return;
            let history = getHistory();
            history = [query, ...history.filter(item => item !== query)];
            localStorage.setItem(STORAGE_KEY, JSON.stringify(history.slice(0, 50)));
        }}

        function updateSuggest() {{
            const input = document.getElementById('search-input');
            const suggestList = document.getElementById('suggest-list');
            if (!input || !suggestList) return;
            
            const query = input.value.trim().toLowerCase();
            const history = getHistory();
            let filtered = (query === "") ? history.slice(0, 5) : history.filter(item => item.toLowerCase().includes(query)).slice(0, 5);

            currentSuggestIndex = -1;

            if (filtered.length > 0) {{
                suggestList.innerHTML = filtered.map((item, idx) => 
                    `<div class="suggest-item" id="suggest-item-${{idx}}" onmousedown="applySuggest('${{item.replace(/'/g, "\\'")}}')">${{item}}</div>`
                ).join('');
            }} else {{
                suggestList.innerHTML = '';
            }}
        }}

        function updateSuggestSelection(items) {{
            for (let i = 0; i < items.length; i++) {{
                if (i === currentSuggestIndex) {{
                    items[i].classList.add('selected');
                    document.getElementById('search-input').value = items[i].innerText;
                }} else {{
                    items[i].classList.remove('selected');
                }}
            }}
        }}

        function applySuggest(word) {{
            const input = document.getElementById('search-input');
            input.value = word;
            doSearch();
        }}

        function enterSearchMode() {{
            if (document.body.classList.contains('typing-mode')) return;
            lastScrollY = window.scrollY;
            document.body.classList.add('typing-mode');
            document.querySelector('.container').style.display = 'none';
            document.getElementById('main-header').style.display = 'none';
            history.pushState({{mode: 'typing'}}, "");
            updateSuggest();
        }}

        function exitSearchMode() {{
            const input = document.getElementById('search-input');
            document.body.classList.remove('typing-mode');
            document.querySelector('.container').style.display = 'block';
            document.getElementById('main-header').style.display = 'flex';

            if (input) {{
                input.value = '';
                input.blur();
                document.body.focus();
            }}

            updateSuggest();
            window.scrollTo(0, lastScrollY);
        }}

        window.addEventListener('DOMContentLoaded', () => {{
            const searchInput = document.getElementById('search-input');
            
            searchInput.addEventListener('focus', enterSearchMode);
            searchInput.addEventListener('input', updateSuggest);

            document.getElementById('main-footer').addEventListener('mousedown', (e) => {{
                if (!document.body.classList.contains('typing-mode')) return
                if (e.target !== e.currentTarget) return
                history.back();
            }});

            searchInput.addEventListener('keydown', (e) => {{
                const suggestList = document.getElementById('suggest-list');
                const items = suggestList.getElementsByClassName('suggest-item');
                
                if (items.length > 0) {{
                    if (e.key === 'ArrowDown') {{
                        e.preventDefault();
                        currentSuggestIndex = (currentSuggestIndex + 1) % items.length;
                        updateSuggestSelection(items);
                    }} else if (e.key === 'ArrowUp') {{
                        e.preventDefault();
                        currentSuggestIndex = (currentSuggestIndex - 1 + items.length) % items.length;
                        updateSuggestSelection(items);
                    }} else if (e.key === 'Enter') {{
                        if (currentSuggestIndex >= 0) {{
                            e.preventDefault();
                            applySuggest(items[currentSuggestIndex].innerText);
                        }}
                    }}
                }}

                if (e.key === 'Escape') {{
                    history.back();
                }}
            }});

            window.addEventListener('popstate', (e) => {{
                document.getElementById('search-overlay').style.display = 'none';
                document.getElementById('overlay').style.display = 'none';
                document.body.style.overflow = 'auto';
                // メタタグを元に戻す(ピンチ操作禁止)
                document.getElementById('viewport').setAttribute('content', 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no');
                exitSearchMode();
            }});

            window.addEventListener('keydown', (e) => {{
                if (e.key === 'Escape') {{
                    const isImgFull = document.getElementById('overlay').style.display === 'flex';
                    const isSearchRes = document.getElementById('search-overlay').style.display === 'flex';
                    const isTyping = document.body.classList.contains('typing-mode');
                    if (isImgFull || isSearchRes || isTyping) {{
                        history.back();
                    }}
                }}
            }});
        }});

        function doSearch() {{
            const input = document.getElementById('search-input');
            const q = input.value.trim();
            if(!q) return;
            input.blur();
            saveHistory(q);
            history.pushState({{mode: 'search_res'}}, "");
            renderSearch(q, 1);
        }}

        function renderSearch(query, page) {{
            const overlay = document.getElementById('search-overlay');
            const container = document.getElementById('search-results-container');
            const resCount = document.getElementById('search-res-count');
            const paginationBox = document.getElementById('search-pagination-box');
            if (typeof allData === 'undefined') return;
            
            const hits = allData.filter(d => d.text.toLowerCase().includes(query.toLowerCase()));
            const perPage = 15;
            const totalSearchPages = Math.ceil(hits.length / perPage);
            const startIdx = (page - 1) * perPage;
            const pagedHits = hits.slice(startIdx, startIdx + perPage);
            
            resCount.innerText = `「${{query}}」の検索結果: ${{hits.length}}件`;
            container.innerHTML = "";
            const regex = new RegExp(`(${{query}})`, 'gi');
            pagedHits.forEach(d => {{
                const hText = d.text.replace(regex, '<b style="color:#0084ff">$1</b>');
                const target = (d.page === 1 ? pathPrefix + "index.html" : pathPrefix + "html/index_" + d.page + ".html") + "#card-" + d.id;
                container.innerHTML += `<div class="card" style="cursor:pointer" onclick="closeSearchBeforeNav('${{target}}')"><div class="img-box"><img src="${{pathPrefix + d.img}}" class="thumb"></div><div class="content"><div class="timestamp">PAGE ${{d.page}} | ${{d.time}}</div><div class="text">${{hText}}</div></div></div>`;
            }});

            // --- ページネーション生成 (元画面のロジックを移植) ---
            let sNav = '<div class="pagination">';
            const win = 3; // 元画面と同じウィンドウサイズ
            const start = Math.max(1, page - win);
            const end = Math.min(totalSearchPages, page + win);

            if (totalSearchPages > 1) {{
                // 1ページ目と「..」の表示
                if (start > 1) {{
                    sNav += `<a onclick="renderSearch('${{query.replace(/'/g, "\\'")}}', 1)" class="page-link">1</a>`;
                    if (start > 2) sNav += '<span class="dots">..</span>';
                }}

                // 現在のページ周辺の表示
                for (let i = start; i <= end; i++) {{
                    const active = (i === page) ? 'active' : '';
                    sNav += `<a onclick="renderSearch('${{query.replace(/'/g, "\\'")}}', ${{i}})" class="page-link ${{active}}">${{i}}</a>`;
                 }}

                // 最後のページと「..」の表示
                if (end < totalSearchPages) {{
                    if (end < totalSearchPages - 1) sNav += '<span class="dots">..</span>';
                    sNav += `<a onclick="renderSearch('${{query.replace(/'/g, "\\'")}}', ${{totalSearchPages}})" class="page-link">${{totalSearchPages}}</a>`;
                 }}
             }}
            sNav += '</div>';
            // --------------------------------------------------            
            overlay.style.display = 'flex'; 
            paginationBox.innerHTML = sNav;
            document.body.style.overflow = 'hidden'; 
            container.scrollTop = 0;
        }}

        function closeSearchBeforeNav(target) {{
            exitSearchMode();
            setTimeout(() => {{ location.href = target; }}, 50);
        }}

        function openFull(src) {{ 
            document.getElementById('fullImg').src = src; 
            document.getElementById('overlay').style.display = 'flex'; 
            document.body.style.overflow = 'hidden'; 
            // 画像拡大時のみピンチズームを許可する
            document.getElementById('viewport').setAttribute('content', 'width=device-width, initial-scale=1.0, maximum-scale=10.0, user-scalable=yes');
            history.pushState({{mode: 'img_full'}}, ""); 
        }}
    </script>
    </head><body>
    <div id="overlay" onclick="history.back()"><img id="fullImg" src=""></div>
    <div id="search-overlay" onclick="if(event.target===this) history.back()">
        <div id="search-dialog">
            <div id="search-results-container"></div>
            <div id="search-footer-internal">
                <div id="search-res-count"></div>
                <div id="search-pagination-box"></div>
            </div>
        </div>
    </div>
    <header id="main-header"><div class="header-title">{display_title}</div></header>
    <div class="container">
    """

    for i, s, full_fn in segments_chunk:
        fmt_text = _internal_format(s.text.strip())
        sm, ss = divmod(int(s.start), 60)
        em, es = divmod(int(s.end), 60)
        card_id = f"card-{i:04d}"
        html_content += f"""
        <div class="card" id="{card_id}">
            <div class="img-box" onclick="openFull('{img_rel_path}{full_fn}')"><img src="{img_rel_path}{full_fn}" class="thumb"></div>
            <div class="content">
                <div class="timestamp">{sm:02d}:{ss:02d} - {em:02d}:{es:02d}</div>
                <div class="text">{fmt_text}</div>
            </div>
        </div>"""
    
    html_content += f"""
    </div>
    <footer id="main-footer">
        <div id="search-box">
            <input type="text" id="search-input" placeholder="検索ワードを入力して確定..." 
                   onkeypress="if(event.key==='Enter' && currentSuggestIndex===-1) doSearch()" autocomplete="off">
            <div id="suggest-list"></div>
        </div>
        {nav_html}
    </footer>
    </body></html>"""

    os.makedirs(os.path.dirname(file_path), exist_ok=True)
    with open(file_path, "w", encoding="utf-8") as f:
        f.write(html_content)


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
        
        print(f"指定されたオーディオソース: {args.audio_src}")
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
            
            segments, _ = self.model.transcribe(audio_np, initial_prompt=self.prompt, language=self.lang)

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