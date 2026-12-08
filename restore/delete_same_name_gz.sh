#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="EXECUTE:CB=true!false"
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=delete_same_name_gz.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
TARGET_DIR=/home/xbabu/デスクトップ/rshare/作品復元/src2/data
EXECUTE=true
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail


# 1. .odt ファイルのみから最初の '.' より前の prefix を収集
collect_odt_prefixes() {
  local dir="$1"
  local -n out_prefixes="$2"
  local filepath filename prefix

  shopt -s nullglob
  for filepath in "$dir"/*; do
    [[ -f "$filepath" ]] || continue
    filename="$(basename "$filepath")"
    [[ "$filename" == *.odt ]] || continue

    prefix="${filename%%.*}"
    out_prefixes["$prefix"]=1
  done
}

# 2. 収集した prefix で始まり、末尾が .gz のファイルパスを収集
collect_target_gz_files() {
  local dir="$1"
  local -n in_prefixes="$2"
  local -n out_files="$3"
  local filepath filename prefix

  shopt -s nullglob
  for filepath in "$dir"/*; do
    [[ -f "$filepath" ]] || continue
    filename="$(basename "$filepath")"
    [[ "$filename" == *.gz ]] || continue

    prefix="${filename%%.*}"
    if [[ -n "${in_prefixes[$prefix]:-}" ]]; then
      out_files+=("$filepath")
    fi
  done
}

# 3. 対象ファイルを削除（EXECUTE=false の間は表示のみ）
delete_files() {
  local execute="$1"
  shift
  local filepath

  for filepath in "$@"; do
    if [[ "$execute" == true ]]; then
      rm -f -- "$filepath"
      echo "DELETED: $filepath"
    else
      echo "[DRY-RUN] rm -f -- \"$filepath\""
    fi
  done
}

main() {
  local -A odt_prefixes=()
  local -a target_gz_files=()

  collect_odt_prefixes "$TARGET_DIR" odt_prefixes
  collect_target_gz_files "$TARGET_DIR" odt_prefixes target_gz_files

  if ((${#target_gz_files[@]} > 0)); then
    delete_files "$EXECUTE" "${target_gz_files[@]}"
  fi
}

main
