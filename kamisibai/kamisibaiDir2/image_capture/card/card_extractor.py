import json
import os
import sys
import tempfile
import time

import cv2
from faster_whisper import WhisperModel

from audio.audio_preprocessor import AudioPreprocessor
from util.console_reporter import ConsoleProgressReporter
from const.constants import DEFAULT_SPEAKER_THRESHOLD
from card.integrate_data_builder import IntegrateDataBuilder
from card.integrate_data_level2_builder import IntegrateDataLevel2Builder
from frame.frame_similarity import FrameSimilarityAnalyzer
from frame.reading_analyzer import ReadingAnalyzer
from audio.speaker_diarizer import SpeakerDiarizer


class CardExtractorPipeline:
    """文字起こし・話者分離・同音異語マーク付与・シーン/カード出力を統括する"""

    def __init__(
        self,
        audio_preprocessor=None,
        similarity_analyzer=None,
        reading_analyzer=None,
        speaker_diarizer=None,
        integrate_data_builder=None,
        whisper_model_cls=WhisperModel,
    ):
        self.audio_preprocessor = audio_preprocessor or AudioPreprocessor()
        self.similarity_analyzer = similarity_analyzer or FrameSimilarityAnalyzer()
        self.reading_analyzer = reading_analyzer or ReadingAnalyzer()
        self.speaker_diarizer = speaker_diarizer or SpeakerDiarizer(self.audio_preprocessor)
        self.integrate_data_builder = integrate_data_builder or IntegrateDataBuilder(
            reading_analyzer=self.reading_analyzer
        )
        self.whisper_model_cls = whisper_model_cls

    def extract_cards(
        self,
        video_path,
        output_folder,
        prompt=None,
        lang="ja",
        model_size="base",
        vad_filter=False,
        bg_color="#ffffff",
        scene_title="",
        scene_dir_name="scene_01",
        enable_diarization=True,
        num_speakers=0,
        speaker_threshold=DEFAULT_SPEAKER_THRESHOLD,
    ):
        scenes_root = os.path.join(output_folder, "scenes")
        os.makedirs(scenes_root, exist_ok=True)

        reporter = ConsoleProgressReporter(time.time())
        reporter.clear_screen()

        with tempfile.TemporaryDirectory(prefix="whisper_prep_") as tmp_dir:
            wav_path = os.path.join(tmp_dir, "work_16k_mono.wav")

            print("[1/3] 音声整形・解析中...")
            reporter.update_timer()
            self.audio_preprocessor.build_preprocessed_wav(video_path, wav_path)

            model = self.whisper_model_cls(model_size, device="cpu", compute_type="int8")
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
                reporter.update_timer()
                sys.stdout.write(f"\r      解析進捗: {segment.end:7.2f}s / {info.duration:7.2f}s")
                sys.stdout.flush()

            speaker_labels = ["UNK"] * len(all_segments)
            speakers_list = []
            diarization_backend = "disabled"
            if enable_diarization:
                print("\n      話者埋め込み・階層的クラスタリング中...")
                reporter.update_timer()
                speaker_labels, speakers_list, diarization_backend = self.speaker_diarizer.diarize_segments(
                    wav_path,
                    all_segments,
                    cache_dir=tmp_dir,
                    num_speakers=num_speakers,
                    threshold=speaker_threshold,
                )

        print("\n[2/3] 全体情報 (config.json) 出力中...")
        title = os.path.splitext(os.path.basename(video_path))[0]
        conflict_map, term_counts = self.reading_analyzer.collect_homophone_conflicts(all_segments)
        prompt_nouns = self.reading_analyzer.extract_prompt_nouns(prompt)
        prompt_reading_map = self.reading_analyzer.build_reading_map(prompt_nouns)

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
            "conflict_rule": "homophone_group_2plus_variants_and_ocr_and_initial_prompt_nouns_all_segments",
            "initial_prompt_nouns": prompt_nouns,
            "speakers": speakers_list,
            "speaker_diarization": {
                "enabled": enable_diarization,
                "backend": diarization_backend,
                "num_speakers": num_speakers,
                "threshold": speaker_threshold,
            },
        }
        with open(os.path.join(output_folder, "config.json"), "w", encoding="utf-8") as f:
            json.dump(project_info, f, ensure_ascii=False, indent=2)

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

        print("[3/3] カードデータ抽出・同音異語マーク付与中...")
        cap = cv2.VideoCapture(video_path)
        total_seg = len(all_segments)
        saved_count = 0
        review_count = 0
        prev_ocr_terms = []
        prev_frame_sig = None
        scene_card_entries = []

        for i, s in enumerate(all_segments):
            reporter.update_timer()
            cap.set(cv2.CAP_PROP_POS_MSEC, s.start * 1000)
            ret, frame = cap.read()
            if ret:
                card_id = f"{i:06d}"
                card_dir = os.path.join(scene_dir, card_id)
                os.makedirs(card_dir, exist_ok=True)

                # 1. 画像保存 (image.webp)
                img_path = os.path.join(card_dir, "image.webp")
                cv2.imwrite(img_path, frame, [int(cv2.IMWRITE_WEBP_QUALITY), 50])

                # 1.5 直前カード画像との類似度算出
                curr_sig = self.similarity_analyzer.compute_frame_signature(frame)
                before_similarity = self.similarity_analyzer.compute_before_similarity(
                    curr_sig, prev_frame_sig
                )
                prev_frame_sig = curr_sig

                # 2. OCR語彙抽出 & ローリング照合用文字列更新 (最大50文字・新語優先)
                curr_ocr_terms = self.reading_analyzer.extract_ocr_terms(frame)
                rolling_hotwords, rolling_terms = self.reading_analyzer.update_rolling_hotwords(
                    prev_ocr_terms, curr_ocr_terms, max_chars=50
                )
                prev_ocr_terms = rolling_terms

                # 3. 信頼度によらず同音異語・OCR競合・initial_prompt名詞競合を非置換で【⚠️~】化
                raw_text = s.text.strip()
                final_text, review_items, corrects = self.reading_analyzer.mark_review_terms(
                    raw_text, conflict_map, term_counts, rolling_terms, prompt_reading_map
                )
                needs_review = len(review_items) > 0
                if needs_review:
                    review_count += 1

                text_path = os.path.join(card_dir, "text.txt")
                with open(text_path, "w", encoding="utf-8") as f_txt:
                    f_txt.write(final_text)

                # 4. カード設定保存 (card_config.json)
                start_str = reporter.format_timestamp(s.start)
                end_str = reporter.format_timestamp(s.end)
                card_config_path = os.path.join(card_dir, "card_config.json")
                card_config_data = {
                    "id": card_id,
                    "start": round(s.start, 3),
                    "end": round(s.end, 3),
                    "time_str": f"{start_str} - {end_str}",
                    "background_color": "#ffffff",
                    "speaker": speaker_labels[i] if i < len(speaker_labels) else "UNK",
                    "before_similarity": before_similarity,
                    "ocr_hotwords_rolling": rolling_hotwords,
                    "corrects": corrects,
                    "needs_review": needs_review,
                    "avg_logprob": round(getattr(s, "avg_logprob", 0.0), 4),
                    "no_speech_prob": round(getattr(s, "no_speech_prob", 0.0), 4),
                    "compression_ratio": round(getattr(s, "compression_ratio", 0.0), 4),
                }
                if needs_review:
                    card_config_data["raw_text"] = raw_text
                    card_config_data["review_terms"] = review_items

                with open(card_config_path, "w", encoding="utf-8") as f_config:
                    json.dump(card_config_data, f_config, ensure_ascii=False, indent=2)

                scene_card_entries.append(
                    {
                        "id": card_id,
                        "start_time": start_str,
                        "end_time": end_str,
                        "speaker": card_config_data["speaker"],
                        "before_similarity": before_similarity,
                    }
                )
                saved_count += 1

            sys.stdout.write(
                f"\r      抽出進捗: {i+1:4} / {total_seg} 件 (要確認: {review_count} 件)"
            )
            sys.stdout.flush()

        cap.release()
        integrate_js_path = self.integrate_data_builder.write_integrate_data_js(
            output_folder,
            [
                {
                    "parentDir": scene_dir_name,
                    "cards": scene_card_entries,
                }
            ],
            conflict_map=conflict_map,
            term_counts=term_counts,
            ocr_terms=prev_ocr_terms,
            prompt_reading_map=prompt_reading_map,
        )
        level2_builder = IntegrateDataLevel2Builder(
            similarity_threshold=self.integrate_data_builder.similarity_threshold,
            other_ratio_threshold=self.integrate_data_builder.other_ratio_threshold,
            summary_char_threshold=self.integrate_data_builder.summary_char_threshold,
            ollama_model=self.integrate_data_builder.ollama_model,
            ollama_host=self.integrate_data_builder.ollama_host,
            enable_summary=self.integrate_data_builder.enable_summary,
            reading_analyzer=self.reading_analyzer,
            mark_summary_conflicts=self.integrate_data_builder.mark_summary_conflicts,
        )
        integrate_level2_js_path = level2_builder.write_integrate_data_level2_js(
            output_folder,
            [
                {
                    "parentDir": scene_dir_name,
                    "cards": scene_card_entries,
                }
            ],
            conflict_map=conflict_map,
            term_counts=term_counts,
            ocr_terms=prev_ocr_terms,
            prompt_reading_map=prompt_reading_map,
        )
        print(
            f"\n\n[+] 処理終了！ 出力先: {output_folder} "
            f"(保存カード数: {saved_count}, 要確認件数: {review_count}, "
            f"話者: {','.join(speakers_list) or 'none'}, "
            f"集約JS: {os.path.basename(integrate_js_path)})\n"
            f"集約level2 JS: {os.path.basename(integrate_level2_js_path)})\n"
        )