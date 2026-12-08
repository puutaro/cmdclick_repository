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
scriptFileName=salvage_odt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
# 正常に開けるODTファイルのパス（ひな形にする）
templateOdt=/home/xbabu/cmdclick/default/salvate/replica/replica.odt
# 抽出した *_content.xml が入っているディレクトリ
xmlDir=/home/xbabu/デスクトップ/share/rossa_restore/rtest/test_remake/src_content_xml
# 復元した .odt の保存先ディレクトリ
odtOutDir=/home/xbabu/デスクトップ/share/rossa_restore/rtest/test_remake/salvate
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script

if [ ! -f "$templateOdt" ]; then
    echo "[エラー] ひな形となる正常なODTファイルが見つかりません: $templateOdt"
    exit 1
fi

mkdir -p "$odtOutDir"

for xml in "$xmlDir"/*.xml; do
    [ -e "$xml" ] || continue
    base=$(basename "$xml")
    out_name="${base%_content.xml}.odt"
    [ "$out_name" = "$base" ] && out_name="${base%.*}.odt"
    output="${odtOutDir}/${out_name}"

    if ! grep -q "</office:document-content>" "$xml"; then
        echo "[スキップ] ${base} (XMLが途中で途切れています)"
        continue
    fi

    tmpdir=$(mktemp -d)
    cp "$templateOdt" "$output"
    cp "$xml" "${tmpdir}/content.xml"

    # 正常なODTの中の content.xml だけを抽出データで上書き更新
    (
        cd "$tmpdir" || exit 1
        zip -q -f "$output" content.xml
        # 万が一 -f で更新されない場合の保険として追加上書き
        zip -q "$output" content.xml
    )

    rm -rf "$tmpdir"
    echo "[復元完了] ${base} -> ${output}"
done
