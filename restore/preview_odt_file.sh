#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=preview_odt_file.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
TARGET_DIR=/home/xbabu/デスクトップ/rshare/restore_work/outodt_fmt_by_ups
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

if [ ! -d "$TARGET_DIR" ]; then
  echo "ディレクトリが存在しません: $TARGET_DIR" >&2
  exit 1
fi

export TARGET_DIR

# fzf の一覧にはファイル名のみを表示し、プレビュー時に TARGET_DIR と結合して実ファイルを判定・抽出する
selected_name=$(
  find "$TARGET_DIR" -maxdepth 1 -type f -printf '%f\0' | sort -z | fzf --read0 \
    --preview '
      name={}
      f="$TARGET_DIR/$name"

      # 拡張子が .odt の場合、または file / mimetype で ODT と判定できる場合のみ抽出
      is_odt=0
      case "$f" in
        *.odt|*.ODT) is_odt=1 ;;
        *)
          if command -v file >/dev/null 2>&1 && file -b --mime-type "$f" 2>/dev/null | grep -q "application/vnd.oasis.opendocument.text"; then
            is_odt=1
          elif unzip -p "$f" mimetype 2>/dev/null | grep -q "application/vnd.oasis.opendocument.text"; then
            is_odt=1
          fi
          ;;
      esac

      if [ "$is_odt" -eq 1 ]; then
        if command -v odt2txt >/dev/null 2>&1; then
          odt2txt "$f" 2>/dev/null
        elif command -v pandoc >/dev/null 2>&1; then
          pandoc -f odt -t plain "$f" 2>/dev/null
        else
          unzip -p "$f" content.xml 2>/dev/null | python3 -c "
import sys, xml.etree.ElementTree as ET
data = sys.stdin.read()
if not data:
    sys.exit(0)
root = ET.fromstring(data)
texts = [t.strip() for t in root.itertext() if t.strip()]
print(\"\n\".join(texts))
"
        fi
      else
        echo "[ODT以外のファイル / バイナリまたは通常テキスト]"
        file -b "$f" 2>/dev/null
      fi
    ' \
    --preview-window='right:65%:wrap'
)

# 選択されたファイル名のフルパスを出力（Enter確定時）
if [ -n "$selected_name" ]; then
  printf '%s\n' "$TARGET_DIR/$selected_name"
fi