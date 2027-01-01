from __future__ import annotations

import argparse
import math
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

from PIL import Image, ImageDraw, ImageFont


@dataclass
class PanelSpec:
    """1コマ分のデータ"""
    speaker: str | None
    dialogue: str | None
    narration: str | None


@dataclass
class Rect:
    x: int
    y: int
    w: int
    h: int


FONT_CANDIDATES = [
    # macOS
    "/System/Library/Fonts/ヒラギノ角ゴシック W6.ttc",
    "/System/Library/Fonts/Supplemental/Arial Unicode.ttf",
    # Linux (Noto / IPA / Takao)
    "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
    "/usr/share/fonts/truetype/noto/NotoSansCJK-Regular.ttc",
    "/usr/share/fonts/truetype/fonts-japanese-gothic.ttf",
    # Windows
    "C:/Windows/Fonts/meiryo.ttc",
    "C:/Windows/Fonts/YuGothM.ttc",
]


def load_font(size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    for path in FONT_CANDIDATES:
        if Path(path).exists():
            try:
                return ImageFont.truetype(path, size=size)
            except OSError:
                continue
    return ImageFont.load_default()


def parse_text_to_panels(text: str) -> list[PanelSpec]:
    """文章をコマごとの PanelSpec に変換する。"""
    raw_units = re.split(r"(?<=[。！？!?])\s*|\n+", text.strip())
    panels: list[PanelSpec] = []

    for unit in raw_units:
        unit = unit.strip()
        if not unit:
            continue

        # 例: 「タロウ「今日はいい天気だね」」や「「間に合うかな？」」
        m = re.match(r"^(?:(?P<speaker>[^「」\s]{1,12})[がは：:]?)?「(?P<dialogue>[^」]+)」(?P<tail>.*)$", unit)
        if m:
            speaker = m.group("speaker")
            dialogue = m.group("dialogue").strip()
            tail = m.group("tail").strip() or None
            panels.append(PanelSpec(speaker=speaker, dialogue=dialogue, narration=tail))
        else:
            panels.append(PanelSpec(speaker=None, dialogue=None, narration=unit))

    return panels or [PanelSpec(speaker=None, dialogue=None, narration="（文章が空です）")]


def layout_4koma(width: int, height: int, margin: int = 36, gutter: int = 24) -> list[Rect]:
    """縦4コマの基本レイアウト"""
    inner_h = height - margin * 2 - gutter * 3
    panel_h = inner_h // 4
    panel_w = width - margin * 2
    return [
        Rect(margin, margin + i * (panel_h + gutter), panel_w, panel_h)
        for i in range(4)
    ]


def layout_dynamic(width: int, height: int, count: int, margin: int = 36, gutter: int = 24) -> list[Rect]:
    """コマ数に応じた可変レイアウト（4コマ以外は2列グリッド中心）"""
    if count == 4:
        return layout_4koma(width, height, margin, gutter)

    cols = 1 if count == 1 else 2
    rows = math.ceil(count / cols)
    panel_w = (width - margin * 2 - gutter * (cols - 1)) // cols
    panel_h = (height - margin * 2 - gutter * (rows - 1)) // rows

    rects: list[Rect] = []
    for i in range(count):
        r, c = divmod(i, cols)
        rects.append(
            Rect(
                x=margin + c * (panel_w + gutter),
                y=margin + r * (panel_h + gutter),
                w=panel_w,
                h=panel_h,
            )
        )
    return rects


def wrap_text(draw: ImageDraw.ImageDraw, text: str, font: ImageFont.ImageFont, max_w: int) -> list[str]:
    """文字単位で折り返す（日本語向け）"""
    lines: list[str] = []
    current = ""
    for ch in text:
        trial = current + ch
        bbox = draw.textbbox((0, 0), trial, font=font)
        if bbox[2] - bbox[0] <= max_w or not current:
            current = trial
        else:
            lines.append(current)
            current = ch
    if current:
        lines.append(current)
    return lines


def draw_speech_bubble(
    draw: ImageDraw.ImageDraw,
    text: str,
    speaker: str | None,
    box: Rect,
    font: ImageFont.ImageFont,
    small_font: ImageFont.ImageFont,
    tail_target: tuple[int, int],
) -> None:
    """吹き出し＋しっぽを描画"""
    pad_x, pad_y = 22, 16
    lines = wrap_text(draw, text, font, max_w=max(80, box.w - pad_x * 2))

    line_h = font.size + 8 if hasattr(font, "size") else 28
    text_h = line_h * len(lines)
    max_line_w = max(
        (draw.textbbox((0, 0), line, font=font)[2] - draw.textbbox((0, 0), line, font=font)[0])
        for line in lines
    )

    bw = min(box.w, max_line_w + pad_x * 2)
    bh = min(box.h, text_h + pad_y * 2)
    bx = box.x + (box.w - bw) // 2
    by = box.y + (box.h - bh) // 2

    # しっぽ（吹き出し下辺中央からターゲットへ）
    cx = bx + bw // 2
    cy = by + bh
    tx, ty = tail_target
    dx, dy = tx - cx, ty - cy
    dist = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / dist, dx / dist
    tail_poly = [
        (cx - nx * 12, cy - 4),
        (cx + nx * 12, cy - 4),
        (tx, ty),
    ]
    draw.polygon(tail_poly, fill="white", outline="black")

    # 吹き出し本体
    draw.rounded_rectangle([bx, by, bx + bw, by + bh], radius=28, fill="white", outline="black", width=3)
    # しっぽの付け根の線を消して一体化
    draw.line([(cx - nx * 10, cy - 2), (cx + nx * 10, cy - 2)], fill="white", width=4)

    # 話者ラベル
    if speaker:
        draw.text((bx + 14, by - 24), speaker, fill="#222222", font=small_font)

    # 本文
    ty_cursor = by + pad_y
    for line in lines:
        draw.text((bx + pad_x, ty_cursor), line, fill="black", font=font)
        ty_cursor += line_h


def draw_narration_box(
    draw: ImageDraw.ImageDraw,
    text: str,
    rect: Rect,
    font: ImageFont.ImageFont,
) -> None:
    """ト書き／ナレーション枠"""
    pad = 14
    lines = wrap_text(draw, text, font, max_w=rect.w - pad * 2)
    line_h = font.size + 6 if hasattr(font, "size") else 24
    box_h = min(rect.h, line_h * len(lines) + pad * 2)

    draw.rounded_rectangle(
        [rect.x, rect.y, rect.x + rect.w, rect.y + box_h],
        radius=8,
        fill="#F4F1EA",
        outline="#222222",
        width=2,
    )
    cursor_y = rect.y + pad
    for line in lines:
        draw.text((rect.x + pad, cursor_y), line, fill="#111111", font=font)
        cursor_y += line_h

def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="文章から4コマ漫画風の画像を生成します。")
    parser.add_argument(
        "-o",
        "--output-dir",
        default=".",
        help="出力先ディレクトリ（デフォルト: カレントディレクトリ）",
    )
    parser.add_argument(
        "--prefix",
        default="demo_4koma",
        help="出力ファイル名の接頭辞（デフォルト: demo_4koma）",
    )
    parser.add_argument(
        "-f",
        "--input-file",
        type=Path,
        help="入力テキストファイルのパス（未指定時はサンプル文章を使用）",
    )
    parser.add_argument(
        "-t",
        "--text",
        help="直接指定する入力テキスト（--input-file より優先）",
    )
    parser.add_argument(
        "--panels-per-page",
        type=int,
        default=4,
        help="1ページあたりのコマ数（デフォルト: 4）",
    )
    return parser.parse_args()

def render_manga_pages(
    text: str,
    output_prefix: str = "manga_page",
    output_dir: str | Path = ".",
    panels_per_page: int = 4,
    page_size: tuple[int, int] = (900, 1280),
) -> list[Path]:
    panels = parse_text_to_panels(text)
    font_dialogue = load_font(26)
    font_narration = load_font(22)
    font_small = load_font(18)

    out_dir = Path(output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    width, height = page_size
    saved_paths: list[Path] = []

    for page_idx in range(0, len(panels), panels_per_page):
        chunk = panels[page_idx : page_idx + panels_per_page]
        img = Image.new("RGB", (width, height), "white")
        draw = ImageDraw.Draw(img)

        rects = layout_dynamic(width, height, len(chunk))

        for i, (panel, rect) in enumerate(zip(chunk, rects)):
            draw.rectangle([rect.x, rect.y, rect.x + rect.w, rect.y + rect.h], outline="black", width=4)

            tone = "#FAFAFA" if i % 2 == 0 else "#F2F4F7"
            draw.rectangle([rect.x + 2, rect.y + 2, rect.x + rect.w - 2, rect.y + rect.h - 2], fill=tone)

            draw.text((rect.x + 10, rect.y + 8), f"#{page_idx + i + 1}", fill="#666666", font=font_small)

            char_x = rect.x + int(rect.w * (0.72 if i % 2 == 0 else 0.28))
            char_y = rect.y + rect.h - 28
            draw.ellipse([char_x - 18, char_y - 36, char_x + 18, char_y], fill="#D9E2EC", outline="#334E68", width=2)

            if panel.narration:
                nar_rect = Rect(rect.x + 16, rect.y + 34, rect.w - 32, 86)
                draw_narration_box(draw, panel.narration, nar_rect, font_narration)

            if panel.dialogue:
                bubble_rect = Rect(
                    rect.x + 36,
                    rect.y + (126 if panel.narration else 42),
                    rect.w - 72,
                    max(90, rect.h - (205 if panel.narration else 120)),
                )
                draw_speech_bubble(
                    draw=draw,
                    text=panel.dialogue,
                    speaker=panel.speaker,
                    box=bubble_rect,
                    font=font_dialogue,
                    small_font=font_small,
                    tail_target=(char_x, char_y - 36),
                )

        out_path = out_dir / f"{output_prefix}_{page_idx // panels_per_page + 1}.png"
        img.save(out_path)
        saved_paths.append(out_path)

    return saved_paths


def main() -> None:
    args = parse_args()

    if args.text is not None:
        source_text = args.text
    elif args.input_file is not None:
        source_text = args.input_file.read_text(encoding="utf-8")
    else:
        source_text = """
        朝の教室。
        田中「おはよう！今日のテスト、勉強した？」
        佐藤「ううん、昨夜ゲームしてて全滅……」
        田中「もう！廊下で一緒に最終確認しよう」
        """

    files = render_manga_pages(
        text=source_text,
        output_prefix=args.prefix,
        output_dir=args.output_dir,
        panels_per_page=args.panels_per_page,
    )
    print("生成完了:", [str(p) for p in files])


if __name__ == "__main__":
    main()