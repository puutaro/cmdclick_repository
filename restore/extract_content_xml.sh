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
scriptFileName=extract_content_xml.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
# 検索対象の親ディレクトリ（サブディレクトリも探索）
srcDir=/home/xbabu/デスクトップ/rshare/作品復元/src/ryokuhaku_ima/2運命の光編/tmp
# 抽出したcontent.xmlの保存先ディレクトリ
outDir=/home/xbabu/デスクトップ/rshare/作品復元/src/ryokuhaku_ima/2運命の光編/tmp/out
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

if [ ! -d "$srcDir" ]; then
    echo "[エラー] 検索対象ディレクトリが存在しません: $srcDir"
    exit 1
fi

mkdir -p "$outDir"

extract_one() {
    local input="$1"
    local base=$(basename "$input")
    local name_no_ext="${base%.*}"
    local dest="${outDir}/${name_no_ext}_content.xml"
    local tmpdir=$(mktemp -d)

    # 1. ZIP構造を修復してcontent.xmlを抽出
    yes | zip -FF "$input" --out "${tmpdir}/fixed.zip" >/dev/null 2>&1
    unzip -qq "${tmpdir}/fixed.zip" "content.xml" -d "$tmpdir" 2>/dev/null

    # 2. 失敗した場合、先頭のゴミデータを削って再試行
    if [ ! -s "${tmpdir}/content.xml" ]; then
        local offset=$(grep -abo -m 1 "PK" "$input" | cut -d: -f1)
        if [ -n "$offset" ] && [ "$offset" -gt 0 ]; then
            dd if="$input" of="${tmpdir}/cut.zip" bs=1 skip="$offset" status=none
            yes | zip -FF "${tmpdir}/cut.zip" --out "${tmpdir}/fixed2.zip" >/dev/null 2>&1
            unzip -qq "${tmpdir}/fixed2.zip" "content.xml" -d "$tmpdir" 2>/dev/null
        fi
    fi

    # 3. 結果判定と保存
    if [ -s "${tmpdir}/content.xml" ]; then
        cp -arv "${tmpdir}/content.xml" "$dest"
        echo "[成功] ${input} -> ${dest}"
    else
        echo "[失敗] ${input} (content.xml の抽出に失敗しました)"
    fi

    rm -rf "$tmpdir"
}

find "$srcDir" -type f -iname "*.odt" | while IFS= read -r file; do
    extract_one "$file"
done

echo "--- 処理完了 ---"
