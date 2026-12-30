import os
import cv2
import argparse
import sys
import json
import time
from faster_whisper import WhisperModel


def update_timer(start_time):
    """最上部に経過時間を固定表示する"""
    elapsed = time.time() - start_time
    sys.stdout.write("\033[s")
    sys.stdout.write("\033[1;1H")
    sys.stdout.write(f"\033[1;33m[ 累計経過時間: {elapsed:7.2f}s ]\033[0m")
    sys.stdout.write("\033[u")
    sys.stdout.flush()


def format_timestamp(seconds):
    """秒数を MM:SS 形式に変換する"""
    m, s = divmod(int(seconds), 60)
    return f"{m:02d}:{s:02d}"


def extract_cards(
    video_path,
    output_folder,
    prompt=None,
    lang="ja",
    model_size="base",
    vad_filter=False,
    bg_color="#ffffff",
    scene_title="",
    scene_dir_name="scene_01",
):
    scenes_root = os.path.join(output_folder, "scenes")
    os.makedirs(scenes_root, exist_ok=True)

    sys.stdout.write("\033[2J\033[H\n")
    start_total = time.time()

    print("[1/3] 音声解析中...")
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

    print("\n[2/3] 全体情報 (config.json) 出力中...")
    title = os.path.splitext(os.path.basename(video_path))[0]
    project_info = {
        "title": title,
        "background_color": bg_color,
        "source_video": os.path.abspath(video_path),
        "duration": info.duration,
        "language": lang,
        "model": model_size,
        "vad_filter": vad_filter,
        "total_segments": len(all_segments),
    }
    with open(os.path.join(output_folder, "config.json"), "w", encoding="utf-8") as f:
        json.dump(project_info, f, ensure_ascii=False, indent=2)

    # シーンフォルダ (デフォルトで scene_01 を作成)
    scene_dir = os.path.join(scenes_root, scene_dir_name)
    os.makedirs(scene_dir, exist_ok=True)

    if scene_title == "":
        scene_title = title

    scene_config = {
        "title": scene_title,
        "background_color": bg_color,
    }
    with open(os.path.join(scene_dir, "scene_config.json"), "w", encoding="utf-8") as f:
        json.dump(scene_config, f, ensure_ascii=False, indent=2)

    print("[3/3] カードデータ抽出・保存中...")
    cap = cv2.VideoCapture(video_path)
    total_seg = len(all_segments)
    saved_count = 0

    for i, s in enumerate(all_segments):
        update_timer(start_total)
        cap.set(cv2.CAP_PROP_POS_MSEC, s.start * 1000)
        ret, frame = cap.read()
        if ret:
            card_id = f"{i:06d}"
            card_dir = os.path.join(scene_dir, card_id)
            os.makedirs(card_dir, exist_ok=True)

            # 1. 画像保存 (image.webp)
            img_path = os.path.join(card_dir, "image.webp")
            cv2.imwrite(img_path, frame, [int(cv2.IMWRITE_WEBP_QUALITY), 50])

            # 2. セリフ保存 (text.txt)
            text_path = os.path.join(card_dir, "text.txt")
            with open(text_path, "w", encoding="utf-8") as f_txt:
                f_txt.write(s.text.strip())

            # 3. カード設定保存 (card_config.json)
            card_config_path = os.path.join(card_dir, "card_config.json")
            card_config_data = {
                "id": card_id,
                "start": round(s.start, 3),
                "end": round(s.end, 3),
                "time_str": f"{format_timestamp(s.start)} - {format_timestamp(s.end)}",
                "background_color": "#ffffff",
            }
            with open(card_config_path, "w", encoding="utf-8") as f_config:
                json.dump(card_config_data, f_config, ensure_ascii=False, indent=2)

            saved_count += 1

        sys.stdout.write(f"\r      抽出進捗: {i+1:4} / {total_seg} 件")
        sys.stdout.flush()

    cap.release()
    print(f"\n\n[+] 処理終了！ 出力先: {output_folder} (保存カード数: {saved_count})")
/home/xbabu/デスクトップ/share/shell/cmdclick/kamisibai/kamisibaiDir2

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", type=str, required=True)
    parser.add_argument("--out", type=str, required=True)
    parser.add_argument("--prompt", type=str, default=None)
    parser.add_argument("--lang", type=str, default="ja")
    parser.add_argument("--model", type=str, default="base")
    parser.add_argument(
        "--vad-filter",
        action="store_true",
        help="有効にするとVAD（音声活動検出）で無音をカットします",
    )
    parser.add_argument(
        "--bg-color",
        type=str,
        default="#ffffff",
        help="config.jsonおよびscene_config.jsonの背景色 (例: #00000000, #ffffff)",
    )
    parser.add_argument(
        "--scene-title",
        type=str,
        default="",
        help="scene title",
    )
    parser.add_argument(
        "--scene-dir-name",
        type=str,
        default="scene_01",
        help="scene dir name",
    )
    args = parser.parse_args()
    extract_cards(
        args.src,
        args.out,
        prompt=args.prompt,
        lang=args.lang,
        model_size=args.model,
        vad_filter=args.vad_filter,
        bg_color=args.bg_color,
        scene_title=args.scene_title,
        scene_dir_name=args.scene_dir_name,
    )


if __name__ == "__main__":
    main()