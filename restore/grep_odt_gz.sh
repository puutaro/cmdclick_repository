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
scriptFileName=grep_odt_gz.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetDir=/home/xbabu/デスクトップ/rshare/作品復元/src2/data
word=師匠
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

if [ -z "${targetDir}" ] || [ -z "${word}" ]; then
  echo "エラー: targetDir と word を指定してください。" >&2
  exit 1
fi

if ! command -v file >/dev/null 2>&1; then
  echo "エラー: 'file' コマンドが見つかりません。" >&2
  exit 1
fi

find "${targetDir}" -type f -print0 | while IFS= read -r -d '' file; do
  # 拡張子ではなくファイルヘッダ（フォーマット）で gzip か判定
  if ! file -b -- "$file" | grep -q "gzip compressed data"; then
    continue
  fi

  # 解凍したストリームが ODT (ZIP) であり content.xml を含むか確認しつつ検索
  matched=$(
    gzip -dc -- "$file" 2>/dev/null \
      | unzip -p - content.xml 2>/dev/null \
      | sed 's/<[^>]*>/\n/g' \
      | sed '/^[[:space:]]*$/d' \
      | GREP_COLORS='mt=01;31' grep -n -C 5 --color=always -F -- "${word}"
  )

  if [ -n "$matched" ]; then
    echo "========================================"
    echo "一致: $file"
    echo "----------------------------------------"
    echo "$matched"
    echo ""
  fi
done