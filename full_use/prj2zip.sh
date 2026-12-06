#!/bin/bash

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
scriptFileName=prj2zip.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
SRC_DIR=/home/haumi/デスクトップ/share/shell/os_goods/cmdclick
DST_DIR=/home/haumi/デスクトップ/share/temp/zip
ZIP_NAME="yomel_project.zip"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
set -euo pipefail

readonly DST_PATH="${DST_DIR}/${ZIP_NAME}"

mkdir -p "${DST_DIR}"
[ -f "${DST_PATH}" ] && rm "${DST_PATH}"

echo "Processing: Finding source files and zipping..."

# 1. ターゲットディレクトリに移動
cd "${SRC_DIR}"

# 2. findコマンドで必要なファイルだけをリストアップしてzipに渡す
#    - 隠しファイル/フォルダ（.*）を除外
#    - vendor フォルダを除外
#    - 実行可能バイナリ（ELF形式など）をfileコマンドの判定等で巻き込まないよう、
#      テキストやGo関連ファイル、設定ファイル等のみを指定、あるいはバイナリを明示的に除外
find . -type f \
    ! -path '*/.*' \
    ! -path '*/vendor/*' \
    | grep -vE '\.(a|o|so)$' \
    | while read -r file; do
        # fileコマンドでバイナリ（ExecutableやELF）を判定して除外
        if file "$file" | grep -qE 'ELF|executable'; then
            continue
        fi
        echo "$file"
      done | zip -r@ "${DST_PATH}"

echo "Success: Created ${DST_PATH}"
