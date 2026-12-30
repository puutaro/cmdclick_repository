import os
import re
import cv2
import argparse
import sys
import json
import time
import shutil
import subprocess
import tempfile
from collections import defaultdict
from difflib import SequenceMatcher
from faster_whisper import WhisperModel

try:
    import pytesseract
except ImportError:
    pytesseract = None

# 読み取得用（どちらか入っていれば自動使用）
try:
    from sudachipy import dictionary as sudachi_dictionary
    from sudachipy import tokenizer as sudachi_tokenizer

    SUDACHI_TOKENIZER = sudachi_dictionary.Dictionary().create()
except Exception:
    SUDACHI_TOKENIZER = None

try:
    from pykakasi import kakasi as pykakasi_cls

    KAKASI_CONVERTER = pykakasi_cls()
except Exception:
    KAKASI_CONVERTER = None


TOKEN_PATTERN = re.compile(r"[A-Za-z0-9\u4e00-\u9fff\u30a0-\u30ff]{2,}")

# 音響的に怪しいとみなす閾値（維持）
LOW_LOGPROB_THRESHOLD = -0.6
HIGH_NO_SPEECH_THRESHOLD = 0.3
HIGH_COMPRESSION_THRESHOLD = 2.2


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


def build_preprocessed_wav(video_path, wav_path):
    """尺を維持したまま 16kHz / mono / 軽度ハイパス / loudnorm の WAV を生成する"""
    if shutil.which("ffmpeg") is None:
        raise RuntimeError("ffmpeg が見つかりません。PATH を確認してください。")

    cmd = [
        "ffmpeg",
        "-y",
        "-loglevel",
        "error",
        "-i",
        video_path,
        "-vn",
        "-ac",
        "1",
        "-ar",
        "16000",
        "-af",
        "highpass=f=80,loudnorm=I=-16:TP=-1.5:LRA=11",
        "-c:a",
        "pcm_s16le",
        wav_path,
    ]
    subprocess.run(cmd, check=True)


def extract_ocr_terms(frame, lang="jpn+eng"):
    """フレームから 2文字以上の漢字・カタカナ・英数字トークンを重複除去して抽出する"""
    if pytesseract is None:
        return []

    try:
        raw_text = pytesseract.image_to_string(frame, lang=lang)
    except Exception:
        return []

    terms = []
    seen = set()
    for token in TOKEN_PATTERN.findall(raw_text):
        if token in seen:
            continue
        seen.add(token)
        terms.append(token)
    return terms


def update_rolling_hotwords(prev_terms, curr_terms, max_chars=50):
    """新しい重複なし語彙を優先して先頭に置き、max_chars 以内に収めた文字列と語彙リストを返す"""
    merged = []
    seen = set()

    for term in curr_terms + prev_terms:
        if term in seen:
            continue
        seen.add(term)
        merged.append(term)

    selected = []
    total_len = 0
    for term in merged:
        add_len = len(term) if not selected else len(term) + 1
        if total_len + add_len > max_chars:
            break
        selected.append(term)
        total_len += add_len

    return " ".join(selected), selected


def is_similar_term(src_token, ocr_term):
    """OCR語彙とASRトークンが誤変換候補として十分近いか判定する"""
    if src_token == ocr_term:
        return False

    # 1文字違いの漢字2〜4文字（例: 高橋 -> 高市）
    if len(src_token) == len(ocr_term) and 2 <= len(src_token) <= 4:
        diff_count = 0
        for c1, c2 in zip(src_token, ocr_term):
            if c1 != c2:
                diff_count += 1
        if diff_count == 1:
            return True

    # 複合語・英字混じりの部分一致/類似（例: 日本版同時 -> 日本版DOGE）
    if len(src_token) >= 4 and len(ocr_term) >= 4:
        ratio = SequenceMatcher(None, src_token, ocr_term).ratio()
        if ratio >= 0.55 and src_token[:2] == ocr_term[:2]:
            return True

    return False


def apply_ocr_correction(text, ocr_terms):
    """OCR語彙リストを用いて text 内の類似誤変換トークンを後段補正する"""
    if not text or not ocr_terms:
        return text, False

    corrected_text = text
    changed = False

    matches = list(TOKEN_PATTERN.finditer(text))
    for m in reversed(matches):
        token = m.group(0)
        if token in ocr_terms:
            continue

        replacement = None
        for term in ocr_terms:
            if is_similar_term(token, term):
                replacement = term
                break

        if replacement is not None:
            start, end = m.span()
            corrected_text = corrected_text[:start] + replacement + corrected_text[end:]
            changed = True

    return corrected_text, changed


def get_reading(token):
    """トークンの読み（カタカナ）を取得する。ライブラリがない場合は空文字を返す"""
    if SUDACHI_TOKENIZER is not None:
        try:
            mode = sudachi_tokenizer.Tokenizer.SplitMode.C
            morphemes = SUDACHI_TOKENIZER.tokenize(token, mode)
            return "".join(m.reading_form() for m in morphemes)
        except Exception:
            pass

    if KAKASI_CONVERTER is not None:
        try:
            converted = KAKASI_CONVERTER.convert(token)
            return "".join(item.get("kana", "") for item in converted)
        except Exception:
            pass

    return ""


def is_low_confidence_segment(segment):
    """Whisperセグメントの音響・信頼度指標から怪しい区間か判定する"""
    avg_logprob = getattr(segment, "avg_logprob", 0.0)
    no_speech_prob = getattr(segment, "no_speech_prob", 0.0)
    compression_ratio = getattr(segment, "compression_ratio", 0.0)

    if avg_logprob < LOW_LOGPROB_THRESHOLD:
        return True
    if no_speech_prob > HIGH_NO_SPEECH_THRESHOLD:
        return True
    if compression_ratio > HIGH_COMPRESSION_THRESHOLD:
        return True
    return False


def collect_homophone_conflicts(segments):
    """動画全体から「同一読みで表記が2種類以上の同音異語グループ（同数除外なし）」を集める"""
    reading_to_terms = defaultdict(set)
    term_counts = defaultdict(int)

    for seg in segments:
        text = seg.text.strip()
        for token in TOKEN_PATTERN.findall(text):
            term_counts[token] += 1
            reading = get_reading(token)
            if reading:
                reading_to_terms[reading].add(token)

    conflict_candidates = {}

    for reading, terms in reading_to_terms.items():
        unique_terms = sorted(terms)
        if len(unique_terms) < 2:
            continue

        for term in unique_terms:
            others = [t for t in unique_terms if t != term]
            conflict_candidates[term] = {
                "reading": reading,
                "candidates": others,
                "count": term_counts[term],
                "reason": "homophone_group",
            }

    return conflict_candidates, term_counts


def mark_review_terms(text, conflict_map, term_counts, is_suspicious_audio):
    """積集合（同音異語グループ かつ 音響が怪しい区間）を【⚠️~】で囲む"""
    if not text or not conflict_map or not is_suspicious_audio:
        return text, []

    marked_text = text
    review_items = []
    matches = list(TOKEN_PATTERN.finditer(text))

    for m in reversed(matches):
        token = m.group(0)
        if token not in conflict_map:
            continue

        info = conflict_map[token]
        start, end = m.span()
        wrapped = f"【⚠️{token}】"
        marked_text = marked_text[:start] + wrapped + marked_text[end:]
        review_items.append(
            {
                "term": token,
                "reading": info["reading"],
                "candidates": info["candidates"],
                "count": term_counts.get(token, 0),
                "reason": f"{info['reason']}+low_audio_conf",
            }
        )

    review_items.reverse()
    return marked_text, review_items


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

    with tempfile.TemporaryDirectory(prefix="whisper_prep_") as tmp_dir:
        wav_path = os.path.join(tmp_dir, "work_16k_mono.wav")

        print("[1/3] 音声整形・解析中...")
        update_timer(start_total)
        build_preprocessed_wav(video_path, wav_path)

        model = WhisperModel(model_size, device="cpu", compute_type="int8")
        segments_gen, info = model.transcribe(
            wav_path,
            beam_size=5,
            initial_prompt=prompt,
            language=lang,
            vad_filter=vad_filter,
            condition_on_previous_text=False,
        )
        all_segments = []
        for segment in segments_gen:
            all_segments.append(segment)
            update_timer(start_total)
            sys.stdout.write(f"\r      解析進捗: {segment.end:7.2f}s / {info.duration:7.2f}s")
            sys.stdout.flush()

    print("\n[2/3] 全体情報 (config.json) 出力中...")
    title = os.path.splitext(os.path.basename(video_path))[0]
    conflict_map, term_counts = collect_homophone_conflicts(all_segments)

    project_info = {
        "title": title,
        "background_color": bg_color,
        "source_video": os.path.abspath(video_path),
        "duration": info.duration,
        "language": lang,
        "model": model_size,
        "vad_filter": vad_filter,
        "total_segments": len(all_segments),
        "conflict_term_count": len(conflict_map),
        "conflict_rule": "homophone_group_2plus_variants_low_audio_conf",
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

    print("[3/3] カードデータ抽出・後段補正・要確認マーク付与中...")
    cap = cv2.VideoCapture(video_path)
    total_seg = len(all_segments)
    saved_count = 0
    corrected_count = 0
    review_count = 0
    prev_ocr_terms = []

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

            # 2. OCR語彙抽出 & ローリング照合用文字列更新 (最大50文字・新語優先)
            curr_ocr_terms = extract_ocr_terms(frame)
            rolling_hotwords, rolling_terms = update_rolling_hotwords(
                prev_ocr_terms, curr_ocr_terms, max_chars=50
            )
            prev_ocr_terms = rolling_terms

            # 3. 後段補正を適用
            raw_text = s.text.strip()
            corrected_text, was_corrected = apply_ocr_correction(raw_text, rolling_terms)
            if was_corrected:
                corrected_count += 1

            # 4. 積集合（同音異語グループ かつ 音響が怪しい区間）に【⚠️~】を付与
            is_suspicious_audio = is_low_confidence_segment(s)
            final_text, review_items = mark_review_terms(
                corrected_text, conflict_map, term_counts, is_suspicious_audio
            )
            needs_review = len(review_items) > 0
            if needs_review:
                review_count += 1

            text_path = os.path.join(card_dir, "text.txt")
            with open(text_path, "w", encoding="utf-8") as f_txt:
                f_txt.write(final_text)

            # 5. カード設定保存 (card_config.json)
            card_config_path = os.path.join(card_dir, "card_config.json")
            card_config_data = {
                "id": card_id,
                "start": round(s.start, 3),
                "end": round(s.end, 3),
                "time_str": f"{format_timestamp(s.start)} - {format_timestamp(s.end)}",
                "background_color": "#ffffff",
                "ocr_hotwords_rolling": rolling_hotwords,
                "corrected": was_corrected,
                "needs_review": needs_review,
                "avg_logprob": round(getattr(s, "avg_logprob", 0.0), 4),
                "no_speech_prob": round(getattr(s, "no_speech_prob", 0.0), 4),
                "compression_ratio": round(getattr(s, "compression_ratio", 0.0), 4),
            }
            if was_corrected or needs_review:
                card_config_data["raw_text"] = raw_text
            if needs_review:
                card_config_data["review_terms"] = review_items

            with open(card_config_path, "w", encoding="utf-8") as f_config:
                json.dump(card_config_data, f_config, ensure_ascii=False, indent=2)

            saved_count += 1

        sys.stdout.write(
            f"\r      抽出進捗: {i+1:4} / {total_seg} 件 "
            f"(補正: {corrected_count} 件 / 要確認: {review_count} 件)"
        )
        sys.stdout.flush()

    cap.release()
    print(
        f"\n\n[+] 処理終了！ 出力先: {output_folder} "
        f"(保存カード数: {saved_count}, 補正件数: {corrected_count}, 要確認件数: {review_count})"
    )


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