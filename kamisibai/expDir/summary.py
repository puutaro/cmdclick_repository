import argparse
from pathlib import Path
import re
import sys
import ollama


def _clip_to_max_chars(text: str, max_chars: int) -> str:
    text = text.strip()
    if len(text) <= max_chars:
        return text
    clipped = text[:max_chars]
    cut = max(
        clipped.rfind("。"),
        clipped.rfind("．"),
        clipped.rfind("！"),
        clipped.rfind("？"),
        clipped.rfind("\n"),
    )
    return clipped[: cut + 1].strip() if cut >= 50 else clipped.strip()


def _split_chunks(text: str, chunk_size: int = 2500, overlap: int = 150) -> list[str]:
    text = text.strip()
    if len(text) <= chunk_size:
        return [text]

    chunks: list[str] = []
    start = 0
    n = len(text)
    while start < n:
        end = min(start + chunk_size, n)
        if end < n:
            boundary = max(
                text.rfind("\n\n", start, end),
                text.rfind("。", start, end),
                text.rfind("\n", start, end),
            )
            if boundary > start + chunk_size // 2:
                end = boundary + (2 if text[boundary : boundary + 2] == "\n\n" else 1)
        chunk = text[start:end].strip()
        if chunk:
            chunks.append(chunk)
        if end >= n:
            break
        start = max(end - overlap, start + 1)
    return chunks


def _chat_summary(
    prompt: str,
    model: str,
    num_ctx: int = 8192,
    temperature: float = 0.2,
) -> str:
    res = ollama.chat(
        model=model,
        messages=[{"role": "user", "content": prompt}],
        options={
            "temperature": temperature,
            "num_ctx": num_ctx,
        },
    )
    content = res["message"]["content"].strip()
    content = re.sub(r"<think>.*?</think>\s*", "", content, flags=re.DOTALL).strip()
    return content


def summarize_to_300(
    text: str,
    model: str = "qwen2.5:14b",
    max_chars: int = 300,
    chunk_size: int = 2500,
    num_ctx: int = 8192,
) -> str:
    text = text.strip()
    if not text:
        return ""

    chunks = _split_chunks(text, chunk_size=chunk_size)

    if len(chunks) == 1:
        merged = chunks[0]
    else:
        partials: list[str] = []
        for i, chunk in enumerate(chunks, start=1):
            print(f"[進捗] 分割要約 {i}/{len(chunks)} を処理中...")
            map_prompt = (
                f"次の文章（全{len(chunks)}分割の{i}番目）の重要な事実・結論・固有名詞を"
                f"落とさず日本語で簡潔に整理してください。前置きは不要です。\n\n{chunk}"
            )
            partials.append(_chat_summary(map_prompt, model=model, num_ctx=num_ctx))
        merged = "\n".join(f"- {p}" for p in partials)

    print("[進捗] 最終要約を生成中...")
    reduce_prompt = (
        f"次の内容を日本語で要約してください。"
        f"重要なポイントを漏らさず、必ず{max_chars}文字以内で出力してください。"
        f"前置き、見出し、箇条書き、文字数カウントは不要です。\n\n{merged}"
    )
    summary = _chat_summary(reduce_prompt, model=model, num_ctx=num_ctx)

    if len(summary) > max_chars:
        print(f"[進捗] {len(summary)}文字になったため再圧縮中...")
        retry_prompt = (
            f"次の要約は{len(summary)}文字あります。意味を保ったまま、"
            f"必ず{max_chars}文字以内の1つの文章群に書き直してください。前置きは不要です。\n\n{summary}"
        )
        summary = _chat_summary(retry_prompt, model=model, num_ctx=num_ctx)

    return _clip_to_max_chars(summary, max_chars=max_chars)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="ローカルLLM (Ollama) でファイルを要約しターミナルに表示するスクリプト"
    )
    parser.add_argument(
        "input_file",
        type=Path,
        help="要約したい文章が入ったファイルパス（UTF-8推奨）",
    )
    parser.add_argument(
        "-m",
        "--model",
        default="qwen2.5:14b",
        help="使用するOllamaモデル名（デフォルト: qwen2.5:14b）",
    )
    parser.add_argument(
        "-n",
        "--max-chars",
        type=int,
        default=300,
        help="最大文字数（デフォルト: 300）",
    )
    parser.add_argument(
        "--chunk-size",
        type=int,
        default=2500,
        help="長文分割サイズ（デフォルト: 2500）",
    )
    parser.add_argument(
        "--num-ctx",
        type=int,
        default=8192,
        help="コンテキスト長（デフォルト: 8192）",
    )
    parser.add_argument(
        "-o",
        "--out",
        type=Path,
        help="任意：要約結果をファイルにも保存する場合のパス",
    )
    parser.add_argument(
        "--encoding",
        default="utf-8",
        help="入力ファイルの文字コード（デフォルト: utf-8）",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()

    if not args.input_file.is_file():
        print(f"エラー: ファイルが見つかりません: {args.input_file}", file=sys.stderr)
        return 1

    text = args.input_file.read_text(encoding=args.encoding, errors="replace")
    result = summarize_to_300(
        text,
        model=args.model,
        max_chars=args.max_chars,
        chunk_size=args.chunk_size,
        num_ctx=args.num_ctx,
    )

    print("\n=== 要約結果 ===")
    print(result)
    print(f"=== 文字数: {len(result)} ===")

    if args.out:
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(result + "\n", encoding="utf-8")
        print(f"[保存] {args.out}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())