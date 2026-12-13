import os
import cv2
import argparse
import sys
import re
import math
import json
import time
from faster_whisper import WhisperModel
from html_libs.save_html_page import save_html_page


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


def generate_storyboard(
    video_path,
    output_folder,
    prompt=None,
    lang="ja",
    model_size="base",
    vad_filter=False,
):
    os.makedirs(os.path.join(output_folder, "img"), exist_ok=True)
    os.makedirs(os.path.join(output_folder, "html"), exist_ok=True)
    sys.stdout.write("\033[2J\033[H\n")
    start_total = time.time()

    print(f"[1/4] 音声解析中...")
    model = WhisperModel(model_size, device="cpu", compute_type="int8")
    segments_gen, info = model.transcribe(
        video_path,
        beam_size=5,
        initial_prompt=prompt,
        language=lang,
        vad_filter=vad_filter,
    )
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
    parser.add_argument('--vad-filter', action='store_true', help='有効にするとVAD（音声活動検出）で無音をカットします')
    args = parser.parse_args()
    generate_storyboard(
        args.src, args.out,
        prompt=args.prompt,
        lang=args.lang,
        model_size=args.model,
        vad_filter=args.vad_filter,
    )

if __name__ == "__main__":
    main()