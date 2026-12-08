#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="SRC_DIR:STXT="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=compress_sakuhin.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
SRC_DIR=/home/haumi/デスクトップ/share/shousetu/作品
SAVE_DIR_NAME="ryokuhaku_archive_tmp"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

case "${1:-}" in
  "") ;;
  *) SRC_DIR="${1}"
esac
if [ ! -d "${SRC_DIR}" ];then
  echo "SRC_DIR not found: ${SRC_DIR}"
  exit 1
fi
case "${2:-}" in
  "") ;;
  *) SAVE_DIR_NAME="${2}"
esac
if [ -z "${SAVE_DIR_NAME}" ];then
  echo "SAVE_DIR_NAME not found: ${SAVE_DIR_NAME}"
  exit 1
fi

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# readonly time_prefix="$(date '+%Y%m%d_%H%M%S')"
readonly ARCHIVE_DIR="$(dirname "${SRC_DIR}")/${SAVE_DIR_NAME}"
mkdir -p "${ARCHIVE_DIR}"
readonly ARCHIVE_OUT="${ARCHIVE_DIR}/${SAVE_DIR_NAME}.7z"

mapfile -d '' -t files < <(find "$SRC_DIR" -type f -name "*.odt" -print0)
total=${#files[@]}
current=0

for f in "${files[@]}"; do
  current=$((current + 1))
  pct=$((current * 100 / total))
  parent_dir_path="$(dirname "$f")"
  parent_dir=$(basename "${parent_dir_path}")
  parent_parent_dir=$(basename "$(dirname "${parent_dir_path}")")
  base_name=$(basename "$f")

  printf "\r%d%% %d/%d %s/%s/%s\033[K" "$pct" "$current" "$total" "${parent_parent_dir}" "$parent_dir" "$base_name" >&2

  rel="${f#$SRC_DIR/}"
  out="$TMP_DIR/作品_解凍/$rel"
  mkdir -p "$(dirname "$out")"

  if unzip -tq "$f" >/dev/null 2>&1; then
    work="$TMP_DIR/work"
    rm -rf "$work"
    mkdir -p "$work"
    unzip -q "$f" -d "$work"
    (cd "$work" && zip -q -0 -X "$out" mimetype && zip -q -0 -r "$out" . -x mimetype)
    rm -rf "$work"
  else
    # printf "\nWARN: ZIPとして展開できないためそのままコピーします: %s\n" "$f" >&2
    cp -p "$f" "$out"
  fi
done
printf "\n" >&2

7z a -t7z -m0=lzma2 -mx=9 -md=256m -ms=on "$ARCHIVE_OUT" "$TMP_DIR/作品_解凍"
