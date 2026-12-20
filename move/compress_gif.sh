#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="LOSSY:NUM=!30..200!10"
setVariableTypes="SCALE:NUM=!10..200!5"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=compress_gif.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
INPUT=/home/haumi/ビデオ/kurayama_nihonsi.gif
# gifsicle: 損失レベル（目安 30〜200） / ffmpeg: 色数目安に変換
LOSSY=80
# 横幅リサイズ率（100 で等倍、例: 75 で75%）
SCALE=80
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

PROGRESS_PID=""
cleanup() {
  if [ -n "$PROGRESS_PID" ] && kill -0 "$PROGRESS_PID" 2>/dev/null; then
    kill "$PROGRESS_PID" 2>/dev/null || true
    wait "$PROGRESS_PID" 2>/dev/null || true
  fi
  if [ -n "${PALETTE:-}" ] && [ -f "$PALETTE" ]; then
    rm -f "$PALETTE"
  fi
  printf '\r\033[K'
}
trap cleanup EXIT

start_progress() {
  local label="$1"
  local target_file="${2:-}"
  local spin='|/-\'
  local i=0
  (
    while true; do
      local ch="${spin:i%4:1}"
      if [ -n "$target_file" ] && [ -f "$target_file" ]; then
        local sz
        sz=$(wc -c < "$target_file" 2>/dev/null | tr -d ' ' || echo 0)
        printf '\r%s %s (出力中: %s B)\033[K' "$ch" "$label" "$sz"
      else
        printf '\r%s %s...\033[K' "$ch" "$label"
      fi
      i=$((i + 1))
      sleep 0.2
    done
  ) &
  PROGRESS_PID=$!
}

stop_progress() {
  if [ -n "$PROGRESS_PID" ] && kill -0 "$PROGRESS_PID" 2>/dev/null; then
    kill "$PROGRESS_PID" 2>/dev/null || true
    wait "$PROGRESS_PID" 2>/dev/null || true
  fi
  PROGRESS_PID=""
}

if [ ! -f "$INPUT" ]; then
  echo "ファイルが見つかりません: $INPUT" >&2
  exit 1
fi

DIR="$(cd "$(dirname "$INPUT")" && pwd)"
BASE="$(basename "$INPUT")"
STEM="${BASE%.*}"
EXT_LOWER="$(printf '%s' "${BASE##*.}" | tr '[:upper:]' '[:lower:]')"

if [ "$EXT_LOWER" != "gif" ]; then
  echo "GIFファイルを指定してください: $INPUT" >&2
  exit 1
fi

OUTPUT="${DIR}/${STEM}_press.gif"

if command -v gifsicle >/dev/null 2>&1; then
  CMD=(gifsicle -O3 "--lossy=${LOSSY}")
  if [ "$SCALE" -ne 100 ]; then
    CMD+=(--scale "$((SCALE))%" --resize-method lanczos)
  fi
  start_progress "gifsicleで圧縮中" "$OUTPUT"
  "${CMD[@]}" "$INPUT" -o "$OUTPUT"
  stop_progress
  printf '\rgifsicle完了\033[K\n'
elif command -v ffmpeg >/dev/null 2>&1; then
  # ffmpeg フォールバック（パレット生成＋ディザリングで圧縮）
  COLORS=$(( 256 - LOSSY ))
  if [ "$COLORS" -lt 16 ]; then COLORS=16; fi
  if [ "$COLORS" -gt 256 ]; then COLORS=256; fi

  if [ "$SCALE" -ne 100 ]; then
    VF="scale=iw*${SCALE}/100:-1:flags=lanczos"
  else
    VF="null"
  fi

  PALETTE="$(mktemp --suffix=.png 2>/dev/null || mktemp -t gif_palette).png"

  start_progress "ffmpegでパレット生成中" ""
  ffmpeg -v error -y -i "$INPUT" -vf "${VF},palettegen=max_colors=${COLORS}:stats_mode=diff" "$PALETTE"
  stop_progress
  printf '\rパレット生成完了\033[K\n'

  start_progress "ffmpegでGIF出力中" "$OUTPUT"
  ffmpeg -v error -y -i "$INPUT" -i "$PALETTE" -lavfi "${VF}[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=3" "$OUTPUT"
  stop_progress
  printf '\rGIF出力完了\033[K\n'
else
  echo "gifsicle または ffmpeg をインストールしてください。" >&2
  exit 1
fi

ORIG_BYTES=$(wc -c < "$INPUT" | tr -d ' ')
NEW_BYTES=$(wc -c < "$OUTPUT" | tr -d ' ')
echo "保存完了: $OUTPUT (${ORIG_BYTES} B -> ${NEW_BYTES} B)"