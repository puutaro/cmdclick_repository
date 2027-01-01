import argparse

from card.card_extractor import CardExtractorPipeline
from const.constants import DEFAULT_SPEAKER_THRESHOLD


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
    parser.add_argument(
        "--no-diarization",
        action="store_true",
        help="話者分離を無効化します",
    )
    parser.add_argument(
        "--num-speakers",
        type=int,
        default=0,
        help="話者数を固定する場合に指定します（0で自動推定）",
    )
    parser.add_argument(
        "--speaker-threshold",
        type=float,
        default=DEFAULT_SPEAKER_THRESHOLD,
        help="階層的クラスタリングのコサイン距離閾値",
    )
    args = parser.parse_args()

    pipeline = CardExtractorPipeline()
    pipeline.extract_cards(
        args.src,
        args.out,
        prompt=args.prompt,
        lang=args.lang,
        model_size=args.model,
        vad_filter=args.vad_filter,
        bg_color=args.bg_color,
        scene_title=args.scene_title,
        scene_dir_name=args.scene_dir_name,
        enable_diarization=not args.no_diarization,
        num_speakers=args.num_speakers,
        speaker_threshold=args.speaker_threshold,
    )


if __name__ == "__main__":
    main()