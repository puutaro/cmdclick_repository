import os
import cv2
import argparse
import sys
import json
import time
import torch
import librosa
from faster_whisper import WhisperModel
from transformers import pipeline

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

def transcribe_segment_with_anime_whisper(
    audio_slice,
    sampling_rate,
    asr_pipe,
    lang="ja",
):
    """
    litagin/anime-whisper (Transformers pipeline) を呼び出し、
    メモリ上の音声スライスからテキストを生成する関数
    """
    try:
        generate_kwargs = {
            "language": lang,
            "task": "transcribe",
            "return_timestamps": True,
        }
        result = asr_pipe(
            {"raw": audio_slice, "sampling_rate": sampling_rate},
            generate_kwargs=generate_kwargs,
        )
        if isinstance(result, dict):
            return result.get("text", "").strip()
        return str(result).strip()
    except Exception as e:
        print(f"\n[-] anime-whisper推論エラー: {e}")
        return ""

def extract_cards_with_anime_whisper(
    video_path,
    output_folder,
    model_id="base",
    asr_model_id="litagin/anime-whisper",
    lang="ja",
    bg_color="#ffffff",
    scene_title="",
    scene_dir_name="scene_01",
    vad_filter=True,
    condition_on_previous_text=True,
):
    scenes_root = os.path.join(output_folder, "scenes")
    os.makedirs(scenes_root, exist_ok=True)

    sys.stdout.write("\033[2J\033[H\n")
    start_total = time.time()

    device = "cuda" if torch.cuda.is_available() else "cpu"
    print(f"[0/4] 使用デバイス: {device.upper()}")

    disable_values = ["off", "none", ""]
    use_anime_whisper = asr_model_id and str(asr_model_id).lower() not in disable_values

    asr_pipe = None

    if use_anime_whisper:
        print(f"      音声認識モデル ({asr_model_id}) をロード中...")
        try:
            torch_dtype = torch.float16 if device == "cuda" else torch.float32
            asr_pipe = pipeline(
                "automatic-speech-recognition",
                model=asr_model_id,
                device=0 if device == "cuda" else -1,
                dtype=torch_dtype,
            )
            if getattr(asr_pipe, "tokenizer", None) is not None:
                asr_pipe.tokenizer.clean_up_tokenization_spaces = False
        except Exception as e:
            print(f"[-] モデルのロードに失敗しました ({asr_model_id}): {e}")
            print("[-] Faster-Whisper単体モードにフォールバックします。")
            use_anime_whisper = False
    else:
        print("      追加ASRモデルは使用しません（Faster-Whisper単体モードで実行）")

    print("[1/4] VADおよびタイムスタンプ区間の抽出中...")
    whisper_vad = WhisperModel(model_id, device="cpu", compute_type="int8")
    segments_gen, info = whisper_vad.transcribe(
        video_path,
        beam_size=5,
        language=lang,
        vad_filter=vad_filter,
        condition_on_previous_text=condition_on_previous_text,
    )

    target_segments = []
    for segment in segments_gen:
        target_segments.append({
            "start": segment.start,
            "end": segment.end,
            "text": segment.text.strip(),
        })
        update_timer(start_total)
        sys.stdout.write(f"\r      区間検出進捗: {segment.end:7.2f}s / {info.duration:7.2f}s")
        sys.stdout.flush()

    print(f"\n      区間抽出完了: {len(target_segments)} 件（結合なし）")

    full_audio = None
    target_sr = 16000

    if use_anime_whisper and asr_pipe is not None:
        print("[2/4] 動画からの音声一括抽出・メモリロード中...")
        target_sr = asr_pipe.feature_extractor.sampling_rate
        audio_wav_path = os.path.join(output_folder, "temp_audio.wav")
        os.system(f"ffmpeg -y -i \"{video_path}\" -ar {target_sr} -ac 1 \"{audio_wav_path}\" > /dev/null 2>&1")
        if os.path.exists(audio_wav_path):
            full_audio, _ = librosa.load(audio_wav_path, sr=target_sr)
            os.remove(audio_wav_path)
    else:
        print("[2/4] 追加ASR未使用のため音声一括抽出をスキップ...")

    print("[3/4] テキスト生成フェーズ...")
    processed_segments = []
    total_seg = len(target_segments)

    for i, s in enumerate(target_segments):
        update_timer(start_total)

        asr_text = ""
        if use_anime_whisper and full_audio is not None:
            start_sample = max(0, int(s["start"] * target_sr))
            end_sample = min(len(full_audio), int(s["end"] * target_sr))
            audio_slice = full_audio[start_sample:end_sample]

            if len(audio_slice) > int(target_sr * 0.05):
                asr_text = transcribe_segment_with_anime_whisper(
                    audio_slice, target_sr,
                    asr_pipe, lang=lang)

        if not asr_text:
            asr_text = s["text"]

        processed_segments.append({
            "start": s["start"],
            "end": s["end"],
            "text": asr_text.strip()
        })

        mode_label = "anime-whisper抽出" if use_anime_whisper else "Faster-Whisper抽出"
        sys.stdout.write(f"\r      {mode_label}進捗: {i+1:4} / {total_seg} 件完了")
        sys.stdout.flush()

    title = os.path.splitext(os.path.basename(video_path))[0]
    project_info = {
        "title": title,
        "background_color": bg_color,
        "source_video": os.path.abspath(video_path),
        "duration": info.duration,
        "language": lang,
        "vad_filter": vad_filter,
        "condition_on_previous_text": condition_on_previous_text,
        "total_segments": len(processed_segments),
    }
    with open(os.path.join(output_folder, "config.json"), "w", encoding="utf-8") as f:
        json.dump(project_info, f, ensure_ascii=False, indent=2)

    scene_dir = os.path.join(scenes_root, scene_dir_name)
    os.makedirs(scene_dir, exist_ok=True)

    scene_config = {"title": scene_title if scene_title else title, "background_color": bg_color}
    with open(os.path.join(scene_dir, "scene_config.json"), "w", encoding="utf-8") as f:
        json.dump(scene_config, f, ensure_ascii=False, indent=2)

    print("\n[4/4] カードデータ（画像・テキスト・設定）抽出・保存中...")
    cap = cv2.VideoCapture(video_path)
    saved_count = 0

    for i, s in enumerate(processed_segments):
        update_timer(start_total)

        mid_time_msec = (s["start"] + (s["end"] - s["start"]) / 2) * 1000
        cap.set(cv2.CAP_PROP_POS_MSEC, mid_time_msec)
        ret, frame = cap.read()

        if ret:
            card_id = f"{i:04d}"
            card_dir = os.path.join(scene_dir, card_id)
            os.makedirs(card_dir, exist_ok=True)

            img_path = os.path.join(card_dir, "image.webp")
            cv2.imwrite(img_path, frame, [int(cv2.IMWRITE_WEBP_QUALITY), 60])

            text_path = os.path.join(card_dir, "text.txt")
            with open(text_path, "w", encoding="utf-8") as f_txt:
                f_txt.write(s["text"])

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

        sys.stdout.write(f"\r      画像・カード出力進捗: {i+1:4} / {total_seg} 件")
        sys.stdout.flush()

    cap.release()
    print(f"\n\n[+] 処理終了！ 出力先: {output_folder} (保存カード数: {saved_count})")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", type=str, required=True, help="入力動画パス (MP4等)")
    parser.add_argument("--out", type=str, required=True, help="出力先ディレクトリ")
    parser.add_argument("--model", type=str, default="base", help="区間抽出用 faster-whisper model")
    parser.add_argument("--asr-model", "--llm-model", dest="asr_model", type=str, default="litagin/anime-whisper", help="文字起こし用HuggingFaceモデルID (使わない場合は none や off を指定)")
    parser.add_argument("--lang", type=str, default="ja")
    parser.add_argument("--bg-color", type=str, default="#ffffff")
    parser.add_argument("--scene-title", type=str, default="")
    parser.add_argument("--scene-dir-name", type=str, default="scene_01")
    parser.add_argument("--vad-filter", action="store_true", help="有効にするとVADで無音をカットします")
    parser.add_argument(
        "--condition-on-previous-text",
        action=argparse.BooleanOptionalAction,
        default=True,
        help="直前の文字起こし文脈を引き継ぐか（既定: 有効 / --no-condition-on-previous-text で無効）",
    )
    parser.add_argument("--min-duration", type=float, default=3.5, help="未使用（後方互換用）")
    parser.add_argument("--max-gap", type=float, default=0.8, help="未使用（後方互換用）")
    parser.add_argument("--max-duration", type=float, default=15.0, help="未使用（後方互換用）")

    args = parser.parse_args()

    extract_cards_with_anime_whisper(
        args.src,
        args.out,
        model_id=args.model,
        asr_model_id=args.asr_model,
        lang=args.lang,
        bg_color=args.bg_color,
        scene_title=args.scene_title,
        scene_dir_name=args.scene_dir_name,
        vad_filter=args.vad_filter,
        condition_on_previous_text=args.condition_on_previous_text,
    )

if __name__ == "__main__":
    main()