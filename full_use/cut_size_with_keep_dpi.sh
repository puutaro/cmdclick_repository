#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=cut_size_with_keep_dpi.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
SRC="/home/haumi/デスクトップ/share/haumi-gp/erma-haumi/書類/個人情報/face.jpg"
DST="/home/haumi/デスクトップ/share/haumi-gp/erma-haumi/書類/個人情報/face_260x307_300dpi.jpg"
DPI="300"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

if [[ ! -f "$SRC" ]]; then
  echo "Error: file not found: $SRC" >&2
  exit 1
fi
mkdir -p "$(dirname "$DST")"

if command -v magick >/dev/null 2>&1; then
  CONVERT_CMD=(magick)
  IDENTIFY_CMD=(magick identify)
elif command -v convert >/dev/null 2>&1 && command -v identify >/dev/null 2>&1; then
  CONVERT_CMD=(convert)
  IDENTIFY_CMD=(identify)
else
  echo "Error: ImageMagick (magick / convert + identify) not found." >&2
  exit 1
fi

DIM_OUT="$("${IDENTIFY_CMD[@]}" -auto-orient -format "%w %h" "$SRC" 2>&1)" || {
  echo "Error: identify failed: $DIM_OUT" >&2
  exit 1
}
read -r W H <<< "$DIM_OUT"

# 目標比率 260:307 に合わせて、高さ H を維持したときの切り抜き幅を計算
CROP_W=$(awk -v h="$H" 'BEGIN { printf "%d", (h * 260 / 307) + 0.5 }')
CROP_H="$H"

if (( CROP_W > W )); then
  CROP_W="$W"
  CROP_H=$(awk -v w="$W" 'BEGIN { printf "%d", (w * 307 / 260) + 0.5 }')
fi

# 下端を固定 (-gravity South) し、左右を均等に削って 260x307 に縮小
"${CONVERT_CMD[@]}" "$SRC" \
  -auto-orient \
  -gravity South \
  -crop "${CROP_W}x${CROP_H}+0+0" \
  +repage \
  -resize 260x307! \
  -density "$DPI" \
  -units PixelsPerInch \
  -quality 95 \
  "$DST"

# 提出システム対策で EXIF/JFIF の解像度タグも揃える場合
if command -v exiftool >/dev/null 2>&1; then
  exiftool -overwrite_original \
    -XResolution="$DPI" \
    -YResolution="$DPI" \
    -ResolutionUnit=inches \
    "$DST" >/dev/null
fi

echo "Saved: $DST"
if command -v exiftool >/dev/null 2>&1; then
  exiftool -ImageWidth -ImageHeight -XResolution -YResolution -ResolutionUnit "$DST"
else
  "${IDENTIFY_CMD[@]}" -format "%f: %wx%h %x x %y %U\n" "$DST"
fi