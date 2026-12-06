import os
import cv2
import argparse
import sys
import re
import math
import json
import time
from faster_whisper import WhisperModel
from html.save_html_page import save_html_page


# --- エスケープシーケンス用設定 ---
MOVE_TOP = "\033[H"
CLEAR_LINE = "\033[K"

def format_text(text):
    if len(text) <= 10: return text
    return re.sub(r'([。、！？])', r'\1<br>', text)

def update_timer(start_time):
    """最上部に経過時間を固定表示する"""
    elapsed = time.time() - start_time
    sys.stdout.write(f"\033[s")
    sys.stdout.write(f"\033[1;1H")
    sys.stdout.write(f"\033[1;33m[ 累計経過時間: {elapsed:7.2f}s ]\033[0m")
    sys.stdout.write(f"\033[u")
    sys.stdout.flush()

# def save_html_page(page_idx, total_pages, segments_chunk, output_folder, display_title):
#     html_folder = os.path.join(output_folder, "html")
#     if page_idx == 1:
#         file_path = os.path.join(output_folder, "index.html")
#         img_rel_path = "img/"
#         zoom_rel_path = "html/"
#         data_js_path = "data.js"
#         link_prefix = "html/"
#         to_index_link = "index.html"
#     else:
#         file_path = os.path.join(html_folder, f"index_{page_idx}.html")
#         img_rel_path = "../img/"
#         zoom_rel_path = ""
#         data_js_path = "../data.js"
#         link_prefix = ""
#         to_index_link = "../index.html"

#     def generate_nav(current, total):
#         nav = '<div class="pagination">'
#         win = 5 
#         start = max(1, current - win)
#         end = min(total, current + win)
#         if start > 1:
#             nav += f'<a href="{to_index_link}" class="page-link">1</a>'
#             if start > 2: nav += '<span class="dots">..</span>'
#         for i in range(start, end + 1):
#             active = 'active' if i == current else ''
#             target = to_index_link if i == 1 else f"{link_prefix}index_{i}.html"
#             nav += f'<a href="{target}" class="page-link {active}">{i}</a>'
#         if end < total:
#             if end < total - 1: nav += '<span class="dots">..</span>'
#             nav += f'<a href="{link_prefix}index_{total}.html" class="page-link">{total}</a>'
#         nav += '</div>'
#         return nav

#     nav_html = generate_nav(page_idx, total_pages)

#     def _internal_format(text):
#         return text.replace("\\n", "<br>").replace("\n", "<br>")

#     def generate_zoom_page(card_index, img_filename):
#         zoom_file_path = os.path.join(html_folder, f"zoom_{card_index:04d}.html")
        
#         zoom_html = f"""<!DOCTYPE html>
# <html lang="ja">
# <head>
#     <meta charset="utf-8">
#     <meta name="viewport" content="width=device-width, initial-scale=1.0">
#     <title>拡大表示 - {img_filename}</title>
#     <style>
#         html, body {{ margin: 0; padding: 0; width: 100%; height: 100%; background: #000; display: flex; justify-content: center; align-items: center; overflow: auto; cursor: pointer; }}
#         /* 縦横比を維持しつつ、画面に収まる初期サイズ */
#         .zoom-img {{ max-width: 100%; max-height: 100%; object-fit: contain; display: block; }}
#     </style>
# </head>
# <!-- window.history.back() から window.close() に変更 -->
# <body onclick="closeOrBack();">
#     <script>
#         function closeOrBack() {{
#             // 履歴の長さが1（新規タブで開いた）ならタブを閉じ、それ以外（同一タブ遷移）なら戻る
#             if (window.history.length <= 1) {{
#                 window.close();
#                 return
#             }}
#             window.history.back();
#         }}
#         window.addEventListener('keydown', function(e) {{
#             if (e.key !== 'Escape') return
#             e.preventDefault(); 
#             // Escapeキーでもタブを閉じるように変更
#             window.close();
#         }});
#     </script>
#     <img src="../img/{img_filename}" class="zoom-img" alt="Zoomed Image">
# </body>
# </html>
# """
#         os.makedirs(os.path.dirname(zoom_file_path), exist_ok=True)
#         with open(zoom_file_path, "w", encoding="utf-8") as f_zoom:
#             f_zoom.write(zoom_html)
#    # ----------------------------------------------------

#     html_content = f"""
#     <!DOCTYPE html>
#     <html lang="ja"><head><meta charset="utf-8">
#     <meta id="viewport" name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
#     <title>{display_title} - P.{page_idx}</title>
#     <style>
#         body {{ font-family: 'Helvetica Neue', Arial, sans-serif; background: #f0f2f5; color: #1c1e21; margin: 0; padding-top: 80px; padding-bottom: 120px; overflow-x: hidden; }}
#         #main-header {{ position: fixed; top: 0; left: 0; width: 100%; background: rgba(255, 255, 255, 0.98); border-bottom: 1px solid #ddd; z-index: 5000; box-shadow: 0 2px 10px rgba(0,0,0,0.08); display: flex; justify-content: center; align-items: center; padding: 15px 0; transition: transform 0.3s ease; }}
#         #main-footer {{ position: fixed; bottom: 0; left: 0; width: 100%; background: rgba(255, 255, 255, 0.98); border-top: solid 1px #ddd; padding: 15px 0; z-index: 6000; display: flex; flex-direction: column; align-items: center; gap: 12px; transition: all 0.3s ease; }}
        
#         .header-hidden {{ transform: translateY(-100%); }}
#         .footer-hidden {{ transform: translateY(100%); }}

#         .header-title {{ font-size: 1.2rem; font-weight: bold; color: #1c1e21; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 90%; }}
        
#         #search-box {{ display: flex; flex-direction: column; width: 95%; max-width: 800px; transition: all 0.3s; z-index: 8001; position: relative; }}
#         #search-input {{ 
#             width: 100%;
#             box-sizing: border-box;
#             padding: 15px 25px; 
#             font-size: 1.5rem;
#             border: 3px solid #ddd; 
#             border-radius: 40px 40px 0 0; 
#             outline: none; 
#             background: #fff;
#             -webkit-appearance: none;
#             transition: border-color 0.2s, box-shadow 0.2s;
#         }}

#         #suggest-list {{
#             position: absolute;
#             top: 100%;
#             left: 0;
#             width: 100%;
#             background: #fff;
#             border-radius: 0 0 20px 20px;
#             box-shadow: 0 10px 20px rgba(0,0,0,0.15);
#             display: none;
#             flex-direction: column;
#             overflow: hidden;
#             z-index: 9000;
#             border: 3px solid #ddd;
#             border-top: none;
#             margin-top: -3px;
#             box-sizing: border-box;
#         }}
#         body.typing-mode #suggest-list {{ display: flex; }}
        
#         .suggest-item {{ 
#             padding: 15px 25px; 
#             font-size: 1.3rem; 
#             border-bottom: 1px solid #eee;
#             cursor: pointer;
#             color: #1c1e21;
#             display: flex;
#             align-items: center;
#             background: #fff;
#             transition: transform 0.1s ease-out, background-color 0.2s;
#             -webkit-tap-highlight-color: transparent !important;
#             outline: none !important;
#             user-select: none;
#         }}
#         .suggest-item:active {{
#             transform: scale(1.03);
#             background-color: #e7f3ff !important;
#         }}

#         .suggest-item:last-child {{ border-bottom: none; }}
#         .suggest-item:hover, .suggest-item.selected {{ background: #f0f2f5; }}
#         .suggest-item.selected {{ border-left: 6px solid #0084ff; background: #e7f3ff; }}
#         .suggest-item::before {{ content: '🔍'; margin-right: 15px; opacity: 0.5; }}

#         body.typing-mode #main-footer {{ 
#             background: rgba(0, 0, 0, 0.95); 
#             height: 100%; 
#             top: 0; 
#             justify-content: flex-start;
#             padding-top: 60px; 
#             border: none;
#             z-index: 8000;
#         }}
#         body.typing-mode #search-box {{ transform: none; width: 90%; max-width: 800px; }}
#         body.typing-mode #search-input {{ border-color: #0084ff; box-shadow: 0 0 25px rgba(0,132,255,0.4); }}
#         body.typing-mode #suggest-list {{ border-color: #0084ff; }}
#         body.typing-mode #main-footer .pagination {{ display: none !important; }}

#         .container {{ max-width: 1000px; margin: auto; padding: 0 15px; }}
#         /* bodyにtyping-modeがついている間、メインコンテンツを隠すが、高さは維持する */
#         body.typing-mode .container {{
#             visibility: hidden;    /* 見えなくするが領域は残す */
#             position: absolute;   /* レイアウトを浮かせて検索画面を邪魔しないようにする */
#             top: 0;
#             left: 0;
#             width: 100%;
#             height: auto;
#             pointer-events: none; /* 下のカードを触れないようにする */
#         }}
        
#         .card {{ 
#             background: #fff; 
#             border: 1px solid #ddd; 
#             margin-bottom: 25px; 
#             display: flex; 
#             border-radius: 15px; 
#             overflow: hidden; 
#             scroll-margin-top: 100px; 
#             box-shadow: 0 2px 8px rgba(0,0,0,0.05); 
#             transition: all 0.3s ease;
#             -webkit-tap-highlight-color: rgba(0,0,0,0) !important;
#             -webkit-focus-ring-color: rgba(0,0,0,0) !important;    
#         }}

#         .card:target {{
#             border: 3px solid #0084ff;
#             box-shadow: 0 0 20px rgba(0, 132, 255, 0.5);
#             transform: scale(1.02);
#         }}

#         #search-results-container .card {{
#             transition: all 0.2s ease-out; 
#             user-select: none;
#             -webkit-tap-highlight-color: transparent;
#         }}

#         #search-results-container .card:active {{
#             transform: scale(1.03) !important;
#             box-shadow: 0 1px 4px rgba(0,0,0,0.1);
#         }}

#         /* 画像リンクエリアの設定 */
#         .img-link {{ flex: 0 0 45%; background: #000; display: flex; align-items: center; text-decoration: none; -webkit-tap-highlight-color: transparent; }}
#         img.thumb {{ width: 100%; height: auto; display: block; }}
#         .content {{ padding: 25px; flex: 1; }}
#         .timestamp {{ color: #0084ff; font-size: 1.1rem; margin-bottom: 8px; font-weight: bold; font-family: monospace; }}
#         .text {{ font-size: 1.6rem; line-height: 1.5; color: #050505; word-break: break-all; }}
        
#         #search-overlay {{ position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 9000; display: none; justify-content: center; }}
#         #search-dialog {{ background: #f0f2f5; width: 100%; max-width: 1000px; height: 100%; display: flex; flex-direction: column; }}
#         #search-results-container {{ flex: 1; overflow-y: auto; padding: 20px; }}
#         #search-footer-internal {{ background: #fff; border-top: 1px solid #ddd; display: flex; flex-direction: column; align-items: center; padding: 15px 10px; gap: 10px; flex-shrink: 0; }}
#         #search-res-count {{ font-weight: bold; color: #0084ff; }}
        
#         .pagination {{ display: flex; gap: 6px; flex-wrap: wrap; justify-content: center; align-items: center; }}
#         .page-link {{ text-decoration: none; color: #333; padding: 8px 12px; border-radius: 8px; background: #fff; border: 1px solid #ddd; font-weight: bold; cursor: pointer; min-width: 35px; text-align: center; font-size: 0.9rem; }}
#         .page-link.active {{ background: #0084ff; color: #fff; border-color: #0084ff; }}
#         .dots {{ padding: 8px 12px; color: #888; font-weight: bold; }}
        
#         @media (max-width: 768px) {{ 
#             body {{ padding-top: 70px; padding-bottom: 160px; }}
#             .card {{ flex-direction: column; }} 
#             .text {{ font-size: 2.0rem; }}
#         }}
#     </style>
#     <script src="{data_js_path}"></script>
#     </head><body>
#     <div id="search-overlay" onclick="if(event.target===this) history.back()">
#         <div id="search-dialog">
#             <div id="search-results-container"></div>
#             <div id="search-footer-internal">
#                 <div id="search-res-count"></div>
#                 <div id="search-pagination-box"></div>
#             </div>
#         </div>
#     </div>
#     <header id="main-header"><div class="header-title">{display_title}</div></header>
#     <div class="container">
#     """

#     for i, s, full_fn in segments_chunk:
#         fmt_text = _internal_format(s.text.strip())
#         sm, ss = divmod(int(s.start), 60)
#         em, es = divmod(int(s.end), 60)
#         card_id = f"card-{i:04d}"
        
#         # 各カードに対応する拡大専用HTMLをここで出力
#         generate_zoom_page(i, full_fn)
        
#         zoom_href = f"{zoom_rel_path}zoom_{i:04d}.html"
        
#         # 修正：onclick属性を追加し、PC/スマホで処理を分岐させるJavaScriptを挿入
#         html_content += f"""
#         <div class="card" id="{card_id}">
#             <a href="{zoom_href}" class="img-link" onclick="if(window.innerWidth > 768){{ window.open('{zoom_href}', '_blank'); return false; }}">
#                 <img src="{img_rel_path}{full_fn}" class="thumb">
#             </a>
#             <div class="content">
#                 <div class="timestamp">{sm:02d}:{ss:02d} - {em:02d}:{es:02d}</div>
#                 <div class="text">{fmt_text}</div>
#             </div>
#         </div>"""
    
#     html_content += f"""
#     </div>
#     <footer id="main-footer">
#         <div id="search-box">
#             <input type="text" id="search-input" placeholder="検索ワードを入力して確定..." 
#                    onkeypress="if(event.key==='Enter' && SuggestApp.currentSuggestIndex ===-1) SearchApp.doSearch()" autocomplete="off">
#             <div id="suggest-list"></div>
#         </div>
#         {nav_html}
#     </footer>
#         <script>
#         const pathPrefix = window.location.pathname.includes('/html/') ? "../" : "";
#         // 検索結果画面などからzoom用HTMLを叩くためのプレフィックス
#         const zoomPrefix = window.location.pathname.includes('/html/') ? "" : "html/";

#         const SUGGEST_STORAGE_KEY = (() => {{
#             let p = window.location.pathname;
#             let base = p.substring(0, p.lastIndexOf('/'));
#             if (base.endsWith('/html')) {{
#                 base = base.substring(0, base.lastIndexOf('/html'));
#             }}
#             return 'search_history_' + (base || 'root');
#         }})();


#         const ScrollService = (() => {{

#             const scrollPosiKeySuffix = '_scroll';

#             return {{
#                 lastScrollY: 0,

#                 isProcessingScroll: true,

#                 getScrollPosiFromSStorage: function(){{
#                    return sessionStorage.getItem(window.location.pathname + scrollPosiKeySuffix);
#                 }},
#                 setScrollPosiToSStorage: function(scrollYPosi){{
#                     sessionStorage.setItem(window.location.pathname + scrollPosiKeySuffix, scrollYPosi);
#                 }},

#                 scrollInOpenPage: function(){{
#                     window.scrollTo({{
#                         top: parseFloat(savedPos),
#                         behavior: 'instant' // 瞬時に戻す
#                     }});
#                 }},
#                 handleScroll: function(){{
#                     const searchOverlay = document.getElementById('search-overlay');
#                     const isSearchOpen = searchOverlay && searchOverlay.style.display === 'flex';

#                     if (
#                         !ScrollService.isProcessingScroll
#                         || document.body.classList.contains('typing-mode')
#                         || isSearchOpen
#                     ) {{
#                         return;
#                     }}
#                     const header = document.getElementById('main-header'), footer = document.getElementById('main-footer');
#                     const curY = window.scrollY;
#                     const diff = curY - ScrollService.lastScrollY;
#                     switch (true){{
#                         case curY > 50:
#                             if (diff > 5) {{
#                                 footer.classList.add('footer-hidden');
#                                 header.classList.remove('header-hidden');
#                                 break;
#                             }}
#                             header.classList.add('header-hidden');
#                             footer.classList.remove('footer-hidden');
#                             break;
#                         default:
#                             header.classList.remove('header-hidden');
#                             footer.classList.remove('footer-hidden');
#                             break;
#                     }}
#                     ScrollService.lastScrollY = curY;
#                 }},
#             }}
#         }})();

#         window.addEventListener('scroll', ScrollService.handleScroll, true);

#         const SuggestApp = (() => {{
#             return {{
#                 currentSuggestIndex: -1,

#                 getSuggestHistory: function() {{
#                     try {{
#                         const data = localStorage.getItem(SUGGEST_STORAGE_KEY);
#                         return data ? JSON.parse(data) : [];
#                     }} catch(e) {{ return []; }}
#                 }},
#                 updateSuggest: function() {{
#                     const input = document.getElementById('search-input');
#                     const suggestList = document.getElementById('suggest-list');
#                     if (!input || !suggestList) return;
#                     const query = input.value.trim().toLowerCase();
#                     const suggestHistory = SuggestApp.getSuggestHistory();
#                     let filtered = (query === "") ? suggestHistory.slice(0, 5) : suggestHistory.filter(item => item.toLowerCase().includes(query)).slice(0, 5);

#                     SuggestApp.currentSuggestIndex = -1;

#                     switch(true){{
#                         case filtered.length > 0:
#                             suggestList.innerHTML = filtered.map((item, idx) => 
#                                 `<div class="suggest-item" id="suggest-item-${{idx}}" onmousedown="SearchApp.applySuggest('${{item.replace(/'/g, "\\'")}}')">${{item}}</div>`
#                             ).join('');
#                             break;
#                         default:
#                             suggestList.innerHTML = '';
#                             break
#                     }}
#                 }},
#                 updateSuggestSelection: function(items) {{
#                     for (let i = 0; i < items.length; i++) {{
#                         if (i === SuggestApp.currentSuggestIndex) {{
#                             items[i].classList.add('selected');
#                             document.getElementById('search-input').value = items[i].innerText;
#                             continue;
#                         }}
#                         items[i].classList.remove('selected');
#                     }}
#                 }},
#             }}
#         }})();

#         window.addEventListener('scroll', () => {{
#             // 検索モード中でない時だけ保存
#             if (document.body.classList.contains('typing-mode')) return
#             ScrollService.setScrollPosiToSStorage(window.scrollY)
#         }}, {{ passive: true }});

#         window.addEventListener('DOMContentLoaded', () => {{
#             // 1. ハッシュ(#card-xxxx)がある場合は、ブラウザの標準ジャンプを優先するため何もしない
#             // 2. ナビゲーションタイプを確認
#            const navType = window.performance.getEntriesByType("navigation")[0]?.type;
#             // 3. 'back_forward' (戻る・進む) の時だけ復元を実行
#             const savedPos = ScrollService.getScrollPosiFromSStorage();
#             if (
#                 !window.location.hash
#                 && navType === 'back_forward'
#                 && savedPos
#             ) {{
#                 // ブラウザの自動復元と競合しないよう、微小な遅延を置いて実行
#                 setTimeout(() => {{
#                     ScrollService.scrollInOpenPage();
#                 }}, 50);
#             }}

#             const searchInput = document.getElementById('search-input');
            
#             searchInput.addEventListener('focus', SearchApp.enterSearchMode);
#             searchInput.addEventListener('input', SuggestApp.updateSuggest);

#             window.addEventListener('keydown', (e) => {{
#                 if (e.key !== 'Escape') return
#                 const isSearchRes = document.getElementById('search-overlay').style.display === 'flex';
#                 const isTyping = document.body.classList.contains('typing-mode');
#                 if (!isSearchRes && !isTyping) return;
#                 e.preventDefault();
#                 // 入力欄にフォーカスがある場合、二重に back() が走らないようチェック
#                 if (document.activeElement === searchInput) {{
#                     searchInput.blur(); // フォーカスを外すだけで、上のリスナーに任せるか、ここで1回だけ呼ぶ
#                 }}
#                 history.back();
#             }});

#             document.getElementById('main-footer').addEventListener('mousedown', (e) => {{
#                 if (!document.body.classList.contains('typing-mode')) return
#                 if (e.target !== e.currentTarget) return
#                 history.back();
#             }});

#             searchInput.addEventListener('keydown', (e) => {{
#                 const keySignal = e.key;
#                 if(
#                     keySignal !== 'ArrowDown'
#                     &&  keySignal !== 'ArrowUp'
#                     &&  keySignal !== 'Enter'
#                 ) return
#                 const suggestList = document.getElementById('suggest-list');
#                 const items = suggestList.getElementsByClassName('suggest-item');
#                 const currentSuggestIndex = SuggestApp.currentSuggestIndex;
#                 if (items.length <= 0) return
#                 switch(keySignal) {{
#                     case 'ArrowDown':
#                         e.preventDefault();
#                         SuggestApp.currentSuggestIndex = (currentSuggestIndex + 1) % items.length;
#                         SuggestApp.updateSuggestSelection(items);
#                         break;
#                     case 'ArrowUp':
#                         e.preventDefault();
#                         SuggestApp.currentSuggestIndex = (currentSuggestIndex - 1 + items.length) % items.length;
#                         SuggestApp.updateSuggestSelection(items);
#                         break;
#                     case 'Enter':
#                         if (currentSuggestIndex < 0) break;
#                         e.preventDefault();
#                         SearchApp.applySuggest(items[currentSuggestIndex].innerText);
#                         break;
#                 }}
#             }});

#             window.addEventListener('popstate', (e) => {{
#                 ScrollService.isProcessingScroll = false;
#                 const isTyping = document.body.classList.contains('typing-mode');
#                 const overlay = document.getElementById('search-overlay');
#                 const isOverlayVisible = overlay && overlay.style.display === 'flex';

#                 if (isTyping || isOverlayVisible) {{
#                     // モードを終了させる
#                     SearchApp.exitSearchMode();
#                     // exitSearchModeによって .container が display: block に戻った直後に
#                     // sessionStorageから位置を読み取ってスクロールさせる
#                     const savedPos = ScrollService.getScrollPosiFromSStorage();
#                     if (savedPos) {{
#                         setTimeout(() => {{
#                             ScrollService.scrollInOpenPage();
#                         }}, 50); // 描画の復帰を待つための短いディレイ
#                     }}
#                 }}
#                 setTimeout(() => {{
#                     ScrollService.isProcessingScroll = true;
#                     ScrollService.lastScrollY = window.scrollY;
#                 }}, 100);
#             }});

#         }});
#         const SearchApp = (() => {{
#             // 外部からは見えない、メモリ上にも1つしか存在しない隠し関数
#             const saveSuggestHistory = (query) => {{
#                 if (!query || query.length < 1) return;
#                 let suggestHistory = SuggestApp.getSuggestHistory();
#                 suggestHistory = [query, ...suggestHistory.filter(item => item !== query)];
#                 localStorage.setItem(SUGGEST_STORAGE_KEY, JSON.stringify(suggestHistory.slice(0, 50)));
#             }};

#             // 公開する窓口
#             return {{
#                 doSearch: function() {{
#                     const input = document.getElementById('search-input');
#                     const q = input.value.trim();
#                     if(!q) return;
#                     input.blur();
#                     saveSuggestHistory(q);
#                     history.replaceState({{mode: 'search_res', query: q}}, "");
#                     SearchApp.renderSearch(q, 1);
#                 }},
#                 applySuggest: function(word) {{
#                     const input = document.getElementById('search-input');
#                     input.value = word;
#                     SearchApp.doSearch();
#                 }},
#                 enterSearchMode: function() {{
#                     if (document.body.classList.contains('typing-mode')) return;
#                     // 現在のスクロール位置を一時保存
#                     const curScrollY = window.scrollY;
#                     ScrollService.lastScrollY = curScrollY;
#                     ScrollService.setScrollPosiToSStorage(curScrollY)
#                     document.body.classList.add('typing-mode');
                    
#                     // メインヘッダーなどは隠しても良いが、.containerはvisibilityで制御（CSS側）
#                     document.getElementById('main-header').style.display = 'none';
                    
#                     history.pushState({{mode: 'typing'}}, "");
#                     SuggestApp.updateSuggest();
#                 }},

#                 exitSearchMode: function() {{
#                     document.body.classList.remove('typing-mode');
#                     const container = document.querySelector('.container');
#                     if (container) {{
#                         container.style.visibility = 'visible';
#                         container.style.position = 'static';
#                     }}
#                     // ヘッダーの復帰
#                     const header = document.getElementById('main-header');
#                     if (header) header.style.display = 'flex';
#                     // オーバーレイの非表示
#                     const overlay = document.getElementById('search-overlay');
#                     if (overlay) overlay.style.display = 'none';

#                     // スクロールロックの完全解除
#                     document.body.style.overflow = 'auto'; 
#                     document.body.style.height = ''; // "" (空文字) にするとCSSの設定が優先されるのでより安全

#                     const input = document.getElementById('search-input');
#                     if (input) {{
#                         input.value = '';
#                         input.blur();
#                         document.body.focus();
#                     }}

#                     SuggestApp.updateSuggest();
#                 }},

#                 renderSearch: function(query, page) {{
#                     const overlay = document.getElementById('search-overlay');
#                     const container = document.getElementById('search-results-container');
#                     const resCount = document.getElementById('search-res-count');
#                     const paginationBox = document.getElementById('search-pagination-box');
#                     if (typeof allData === 'undefined') return;
                    
#                     const hits = allData.filter(d => d.text.toLowerCase().includes(query.toLowerCase()));
#                     const perPage = 15;
#                     const totalSearchPages = Math.ceil(hits.length / perPage);
#                     const startIdx = (page - 1) * perPage;
#                     const pagedHits = hits.slice(startIdx, startIdx + perPage);
                    
#                     resCount.innerText = `「${{query}}」の検索結果: ${{hits.length}}件`;
#                     container.innerHTML = "";
#                     const regex = new RegExp(`(${{query}})`, 'gi');
#                     pagedHits.forEach(d => {{
#                         const hText = d.text.replace(regex, '<b style="color:#0084ff">$1</b>');
#                         // IDからzoomページのファイル名（ゼロパディング4桁）を特定
#                         const padId = String(d.id).padStart(4, '0'); // 4桁に揃える
#                         const target = (d.page === 1 ? pathPrefix + "index.html" : pathPrefix + "html/index_" + d.page + ".html") + "#card-" + padId;
                        
#                         const zoomTarget = zoomPrefix + "zoom_" + padId + ".html";
                        
#                         // 検索結果内の画像タップ時も、生成したズーム専用HTMLへ飛ぶように変更
#                         container.innerHTML += `<div class="card" style="cursor:pointer" onclick="SearchApp.closeSearchBeforeNav('${{target}}')"><div class="img-link"><img src="${{pathPrefix + d.img}}" class="thumb"></div><div class="content"><div class="timestamp">PAGE ${{d.page}} | ${{d.time}}</div><div class="text">${{hText}}</div></div></div>`;
#                     }});

#                     let sNav = '<div class="pagination">';
#                     const win = 3;
#                     const start = Math.max(1, page - win);
#                     const end = Math.min(totalSearchPages, page + win);

#                     if (totalSearchPages > 1) {{
#                         if (start > 1) {{
#                             sNav += `<a onclick="SearchApp.renderSearch('${{query.replace(/'/g, "\\'")}}', 1)" class="page-link">1</a>`;
#                             if (start > 2) sNav += '<span class="dots">..</span>';
#                         }}
#                         for (let i = start; i <= end; i++) {{
#                             const active = (i === page) ? 'active' : '';
#                             sNav += `<a onclick="SearchApp.renderSearch('${{query.replace(/'/g, "\\'")}}', ${{i}})" class="page-link ${{active}}">${{i}}</a>`;
#                         }}
#                         if (end < totalSearchPages) {{
#                             if (end < totalSearchPages - 1) sNav += '<span class="dots">..</span>';
#                             sNav += `<a onclick="SearchApp.renderSearch('${{query.replace(/'/g, "\\'")}}', ${{totalSearchPages}})" class="page-link">${{totalSearchPages}}</a>`;
#                         }}
#                     }}
#                     sNav += '</div>';
                    
#                     overlay.style.display = 'flex'; 
#                     paginationBox.innerHTML = sNav;
#                     document.body.style.overflow = 'hidden'; 
#                     container.scrollTop = 0;
#                 }},
#                 closeSearchBeforeNav: function (target) {{
#                     history.back();
#                     // 2. 少しだけ待ってから（履歴の破棄を待つ）、目的のカードへ移動
#                     setTimeout(() => {{
#                         // exitSearchModeはpopstate側で自動で呼ばれるはずだが、
#                         // 念のためここで確実に実行してクリーンアップする
#                         SearchApp.exitSearchMode();
#                         location.href = target;
#                     }}, 100);
#                 }},
#             }};
#         }})();


#     </script>
#     </body></html>"""

#     os.makedirs(os.path.dirname(file_path), exist_ok=True)
#     with open(file_path, "w", encoding="utf-8") as f:
#         f.write(html_content)

def generate_storyboard(video_path, output_folder, prompt=None, lang="ja", model_size="base"):
    os.makedirs(os.path.join(output_folder, "img"), exist_ok=True)
    os.makedirs(os.path.join(output_folder, "html"), exist_ok=True)
    sys.stdout.write("\033[2J\033[H\n")
    start_total = time.time()

    print(f"[1/4] 音声解析中...")
    model = WhisperModel(model_size, device="cpu", compute_type="int8")
    segments_gen, info = model.transcribe(video_path, beam_size=5, initial_prompt=prompt, language=lang)
    all_segments = []
    for segment in segments_gen:
        all_segments.append(segment)
        update_timer(start_total)
        sys.stdout.write(f"\r      解析進捗: {segment.end:7.2f}s / {info.duration:7.2f}s")
        sys.stdout.flush()

    print(f"\n[2/4] 画像抽出中...")
    cap = cv2.VideoCapture(video_path)
    processed_data = []
    total_seg = len(all_segments)
    for i, s in enumerate(all_segments):
        update_timer(start_total)
        cap.set(cv2.CAP_PROP_POS_MSEC, s.start * 1000)
        ret, frame = cap.read()
        if ret:
            full_fn = f"full_{i:04d}.webp"
            cv2.imwrite(os.path.join(output_folder, "img", full_fn), frame, [int(cv2.IMWRITE_WEBP_QUALITY), 50])
            processed_data.append((i, s, full_fn))
        sys.stdout.write(f"\r      抽出進捗: {i+1:4} / {total_seg} 枚")
        sys.stdout.flush()
    cap.release()

    print(f"\n[3/4] 検索データ出力中...")
    search_list = []
    for i, s, full_fn in processed_data:
        search_list.append({"id": f"{i:04d}", "page": math.floor(s.start / 300) + 1, "time": f"{int(s.start//60):02d}:{int(s.start%60):02d}", "text": s.text.strip(), "img": f"img/{full_fn}"})
    with open(os.path.join(output_folder, "data.js"), "w", encoding="utf-8") as f:
        f.write("const allData = "); json.dump(search_list, f, ensure_ascii=False); f.write(";")

    print(f"[4/4] HTML出力中...")
    pages_data = []
    if processed_data:
        max_s = processed_data[-1][1].start
        total_p = math.ceil(max_s / 300) if max_s > 0 else 1
        for p in range(1, total_p + 1):
            chunk = [d for d in processed_data if (p-1)*300 <= d[1].start < p*300]
            if chunk: pages_data.append(chunk)
    
    title = os.path.basename(video_path)
    for idx, chunk in enumerate(pages_data):
        update_timer(start_total)
        save_html_page(idx + 1, len(pages_data), chunk, output_folder, title)
        sys.stdout.write(f"\r      出力進捗: {idx+1:4} / {len(pages_data)} ページ")
        sys.stdout.flush()

    print(f"\n\n[+] 処理終了！ 出力: {os.path.join(output_folder, 'index.html')}")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--src', type=str, required=True)
    parser.add_argument('--out', type=str, required=True)
    parser.add_argument('--prompt', type=str, default=None)
    parser.add_argument('--lang', type=str, default="ja")
    parser.add_argument('--model', type=str, default="base")
    args = parser.parse_args()
    generate_storyboard(args.src, args.out, prompt=args.prompt, lang=args.lang, model_size=args.model)

if __name__ == "__main__":
    main()