import os
import cv2
import argparse
import sys
import json
import time
import torch
import librosa
import threading
from transformers import pipeline

def run_with_live_timer(start_total, fn):
    """長時間かかる処理の実行中も最上部タイマーを更新する"""
    stop_event = threading.Event()

    def _ticker():
        while not stop_event.is_set():
            update_timer(start_total)
            stop_event.wait(0.5)

    t = threading.Thread(target=_ticker, daemon=True)
    t.start()
    try:
        return fn()
    finally:
        stop_event.set()
        t.join(timeout=1.0)
        update_timer(start_total)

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


def extract_audio_array(video_path, output_folder, target_sr):
    """動画からモノラル音声を抽出し、NumPy配列として読み込む"""
    audio_wav_path = os.path.join(output_folder, "_temp_kotoba_audio.wav")
    cmd = f'ffmpeg -y -i "{video_path}" -ar {target_sr} -ac 1 "{audio_wav_path}" > /dev/null 2>&1'
    os.system(cmd)
    if not os.path.exists(audio_wav_path):
        raise RuntimeError(f"音声の抽出に失敗しました: {video_path}")
    try:
        audio_data, _ = librosa.load(audio_wav_path, sr=target_sr)
        duration = len(audio_data) / float(target_sr)
        return audio_data, duration
    finally:
        if os.path.exists(audio_wav_path):
            os.remove(audio_wav_path)


def extract_cards(
    video_path,
    output_folder,
    prompt=None,
    lang="ja",
    model_size="kotoba-tech/kotoba-whisper-v2.0",
    vad_filter=False,
    bg_color="#ffffff",
    scene_title="",
    scene_dir_name="scene_01",
):
    scenes_root = os.path.join(output_folder, "scenes")
    os.makedirs(scenes_root, exist_ok=True)

    sys.stdout.write("\033[2J\033[H\n")
    start_total = time.time()

    device_idx = 0 if torch.cuda.is_available() else -1
    torch_dtype = torch.float16 if torch.cuda.is_available() else torch.float32
    device_label = "CUDA" if torch.cuda.is_available() else "CPU"

    print(f"[1/3] kotoba-whisper ({model_size}) ロードおよび音声解析中... [{device_label}]")
    update_timer(start_total)

    asr_pipe = pipeline(
        "automatic-speech-recognition",
        model=model_size,
        device=device_idx,
        dtype=torch_dtype,
    )
    if getattr(asr_pipe, "tokenizer", None) is not None:
        asr_pipe.tokenizer.clean_up_tokenization_spaces = False

    target_sr = getattr(asr_pipe.feature_extractor, "sampling_rate", 16000)
    audio_data, audio_duration = extract_audio_array(video_path, output_folder, target_sr)
    update_timer(start_total)

    generate_kwargs = {"task": "transcribe"}
    if lang:
        generate_kwargs["language"] = lang

    sys.stdout.write("\n      音声認識推論を実行中（長尺・CPU時は時間がかかります）...")
    sys.stdout.flush()

    result = run_with_live_timer(
        start_total,
        lambda: asr_pipe(
            {"raw": audio_data, "sampling_rate": target_sr},
            chunk_length_s=30,
            return_timestamps=True,
            generate_kwargs=generate_kwargs,
        ),
    )
    update_timer(start_total)

    all_segments = []
    chunks = result.get("chunks") if isinstance(result, dict) else None

    if chunks:
        for ch in chunks:
            ts = ch.get("timestamp") or (None, None)
            start_sec = ts[0] if ts[0] is not None else 0.0
            end_sec = ts[1] if ts[1] is not None else max(start_sec + 1.0, audio_duration)
            text_val = (ch.get("text") or "").strip()
            if text_val:
                all_segments.append({
                    "start": float(start_sec),
                    "end": float(end_sec),
                    "text": text_val,
                })
    else:
        fallback_text = (result.get("text") if isinstance(result, dict) else str(result)).strip()
        if fallback_text:
            all_segments.append({
                "start": 0.0,
                "end": float(audio_duration),
                "text": fallback_text,
            })

    print(f"\n      区間抽出完了: {len(all_segments)} 件 (音声長: {audio_duration:7.2f}s)")

    print("[2/3] 全体情報 (config.json) 出力中...")
    title = os.path.splitext(os.path.basename(video_path))[0]
    project_info = {
        "title": title,
        "background_color": bg_color,
        "source_video": os.path.abspath(video_path),
        "duration": audio_duration,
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
        cap.set(cv2.CAP_PROP_POS_MSEC, s["start"] * 1000)
        ret, frame = cap.read()
        if ret:
            card_id = f"{i:04d}"
            card_dir = os.path.join(scene_dir, card_id)
            os.makedirs(card_dir, exist_ok=True)

            # 1. 画像保存 (image.webp)
            img_path = os.path.join(card_dir, "image.webp")
            cv2.imwrite(img_path, frame, [int(cv2.IMWRITE_WEBP_QUALITY), 50])

            # 2. セリフ保存 (text.txt)
            text_path = os.path.join(card_dir, "text.txt")
            with open(text_path, "w", encoding="utf-8") as f_txt:
                f_txt.write(s["text"])

            # 3. カード設定保存 (card_config.json)
            card_config_path = os.path.join(card_dir, "card_config.json")
            card_config_data = {
                "id": card_id,
                "start": round(s["start"], 3),
                "end": round(s["end"], 3),
                "time_str": f"{format_timestamp(s['start'])} - {format_timestamp(s['end'])}",
                "background_color": "#ffffff",
            }
            with open(card_config_path, "w", encoding="utf-8") as f_config:
                json.dump(card_config_data, f_config, ensure_ascii=False, indent=2)

            saved_count += 1

        sys.stdout.write(f"\r      抽出進捗: {i+1:4} / {total_seg} 件")
        sys.stdout.flush()

    cap.release()
    print(f"\n\n[+] 処理終了！ 出力先: {output_folder} (保存カード数: {saved_count})")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", type=str, required=True)
    parser.add_argument("--out", type=str, required=True)
    parser.add_argument("--prompt", type=str, default=None, help="未使用（後方互換用）")
    parser.add_argument("--lang", type=str, default="ja")
    parser.add_argument("--model", type=str, default="kotoba-tech/kotoba-whisper-v2.0")
    parser.add_argument(
        "--vad-filter",
        action="store_true",
        help="未使用（後方互換用）",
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