import os
import cv2
import argparse
import sys
import json
import time
import torch
import librosa
from faster_whisper import WhisperModel
from transformers import Qwen2AudioForConditionalGeneration, AutoProcessor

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

def merge_short_segments(segments, min_duration=3.5, max_gap=0.8, max_duration=15.0):
    """
    短すぎる区間や隣接区間を結合して、音声LLMが文脈を掴みやすくする
    """
    if not segments:
        return []

    merged = []
    cur_start = segments[0].start
    cur_end = segments[0].end
    cur_texts = [segments[0].text]

    for s in segments[1:]:
        gap = s.start - cur_end
        cur_duration = cur_end - cur_start
        next_duration = s.end - cur_start

        if (cur_duration < min_duration or gap <= max_gap) and next_duration <= max_duration:
            cur_end = s.end
            cur_texts.append(s.text)
        else:
            merged.append({
                "start": cur_start,
                "end": cur_end,
                "text": "".join(cur_texts).strip(),
            })
            cur_start = s.start
            cur_end = s.end
            cur_texts = [s.text]

    merged.append({
        "start": cur_start,
        "end": cur_end,
        "text": "".join(cur_texts).strip(),
    })
    return merged

def transcribe_segment_with_qwen(
    audio_slice, sampling_rate, 
    model, processor, device,
    prompt,
    ):
    """
    Qwen2-Audio を実際に呼び出し、メモリ上の音声スライスから
    高精度なテキストを生成・清書する関数（公式仕様準拠）
    """
    try:
        conversation = [
            {
                "role": "user",
                "content": [
                    {"type": "audio", "audio_url": "memory_slice.wav"},
                    {
                        "type": "text",
                        "text": prompt,
                    },
                ],
            }
        ]

        text_prompt = processor.apply_chat_template(conversation, add_generation_prompt=True, tokenize=False)

        inputs = processor(
            text=[text_prompt],
            audio=[audio_slice],
            sampling_rate=sampling_rate,
            return_tensors="pt",
            padding=True
        )

        inputs = {k: v.to(device) for k, v in inputs.items()}

        with torch.no_grad():
            generate_ids = model.generate(**inputs, max_new_tokens=256)

        generate_ids = generate_ids[:, inputs["input_ids"].size(1):]
        response = processor.batch_decode(
            generate_ids, skip_special_tokens=True, 
            clean_up_tokenization_spaces=False)[0]

        return response.strip()

    except Exception as e:
        print(f"\n[-] 音声LLM推論エラー: {e}")
        return ""

def extract_cards_with_real_llm(
    video_path,
    output_folder,
    model_id="large-v3",
    llm_model_id="Qwen/Qwen2-Audio-7B-Instruct",
    lang="ja",
    bg_color="#ffffff",
    scene_title="",
    scene_dir_name="scene_01",
    vad_filter=True,
    min_duration=3.5,
    max_gap=0.8,
    max_duration=15.0,
    prompt="",
):
    scenes_root = os.path.join(output_folder, "scenes")
    os.makedirs(scenes_root, exist_ok=True)

    sys.stdout.write("\033[2J\033[H\n")
    start_total = time.time()

    device = "cuda" if torch.cuda.is_available() else "cpu"
    print(f"[0/4] 使用デバイス: {device.upper()}")

    disable_values = ["off", ""]
    use_llm = llm_model_id and str(llm_model_id).lower() not in disable_values

    model = None
    processor = None

    if use_llm:
        print(f"      音声LLMモデル ({llm_model_id}) をロード中...")
        try:
            torch_dtype = torch.float16 if device == "cuda" else torch.float32
            processor = AutoProcessor.from_pretrained(llm_model_id)
            model = Qwen2AudioForConditionalGeneration.from_pretrained(
                llm_model_id,
                torch_dtype=torch_dtype
            ).to(device)
            model.eval()
        except Exception as e:
            print(f"[-] LLMモデルのロードに失敗しました ({llm_model_id}): {e}")
            print("[-] Whisper単体モードにフォールバックします。")
            use_llm = False
    else:
        print("      音声LLMは使用しません（Whisper単体モードで実行）")

    print("[1/4] 高精度VADおよびタイムスタンプ区間の抽出中...")
    whisper_fallback = WhisperModel(model_id, device="cpu", compute_type="int8")
    segments_gen, info = whisper_fallback.transcribe(
        video_path,
        beam_size=5,
        language=lang,
        vad_filter=vad_filter,
    )

    raw_segments = []
    for segment in segments_gen:
        raw_segments.append(segment)
        update_timer(start_total)
        sys.stdout.write(f"\r      区間検出進捗: {segment.end:7.2f}s / {info.duration:7.2f}s")
        sys.stdout.flush()

    target_segments = merge_short_segments(
        raw_segments,
        min_duration=min_duration,
        max_gap=max_gap,
        max_duration=max_duration,
    )
    print(f"\n      区間結合完了: {len(raw_segments)} 件 -> {len(target_segments)} 件")

    full_audio = None
    target_sr = 16000

    if use_llm and model is not None and processor is not None:
        print("[2/4] 動画からの音声一括抽出・メモリロード中...")
        target_sr = processor.feature_extractor.sampling_rate
        audio_wav_path = os.path.join(output_folder, "temp_audio.wav")
        os.system(f"ffmpeg -y -i \"{video_path}\" -ar {target_sr} -ac 1 \"{audio_wav_path}\" > /dev/null 2>&1")
        if os.path.exists(audio_wav_path):
            full_audio, _ = librosa.load(audio_wav_path, sr=target_sr)
            os.remove(audio_wav_path)
    else:
        print("[2/4] LLM未使用のため音声一括抽出をスキップ...")

    print("[3/4] テキスト生成・清書フェーズ...")
    processed_segments = []
    total_seg = len(target_segments)

    for i, s in enumerate(target_segments):
        update_timer(start_total)

        llm_text = ""
        if use_llm and full_audio is not None:
            start_sample = max(0, int(s["start"] * target_sr))
            end_sample = min(len(full_audio), int(s["end"] * target_sr))
            audio_slice = full_audio[start_sample:end_sample]

            if len(audio_slice) > int(target_sr * 0.05):
                llm_text = transcribe_segment_with_qwen(
                    audio_slice, target_sr, 
                    model, processor, device,
                    prompt,
                    )

        if not llm_text:
            llm_text = s["text"]

        processed_segments.append({
            "start": s["start"],
            "end": s["end"],
            "text": llm_text.strip()
        })

        mode_label = "LLM清書" if use_llm else "Whisper抽出"
        sys.stdout.write(f"\r      {mode_label}進捗: {i+1:4} / {total_seg} 件完了")
        sys.stdout.flush()

    title = os.path.splitext(os.path.basename(video_path))[0]
    project_info = {
        "title": title,
        "background_color": bg_color,
        "source_video": os.path.abspath(video_path),
        "duration": info.duration,
        "language": lang,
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
    parser.add_argument("--model", type=str, default="large-v3", help="whisper model")
    parser.add_argument("--llm-model", type=str, default="Qwen/Qwen2-Audio-7B-Instruct", help="使用するHuggingFaceモデルID (使わない場合は none や off を指定)")
    parser.add_argument("--lang", type=str, default="ja")
    parser.add_argument("--bg-color", type=str, default="#ffffff")
    parser.add_argument("--scene-title", type=str, default="")
    parser.add_argument("--scene-dir-name", type=str, default="scene_01")
    parser.add_argument("--vad-filter", action="store_true", help="有効にするとVADで無音をカットします")
    parser.add_argument("--min-duration", type=float, default=3.5, help="結合する最小区間長（秒）")
    parser.add_argument("--max-gap", type=float, default=0.8, help="結合を許容する区間間の最大ギャップ（秒）")
    parser.add_argument("--max-duration", type=float, default=15.0, help="結合後の最大区間長（秒）")
    parser.add_argument("--prompt", type=str, default=None)

    args = parser.parse_args()

    extract_cards_with_real_llm(
        args.src,
        args.out,
        model_id=args.model,
        llm_model_id=args.llm_model,
        lang=args.lang,
        bg_color=args.bg_color,
        scene_title=args.scene_title,
        scene_dir_name=args.scene_dir_name,
        vad_filter=args.vad_filter,
        min_duration=args.min_duration,
        max_gap=args.max_gap,
        max_duration=args.max_duration,
        prompt=args.prompt,
    )

if __name__ == "__main__":
    main()