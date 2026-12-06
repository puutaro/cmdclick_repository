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
scriptFileName=make_cue_from_bin.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
binsDir=/mnt/bigvol/bigshare/娯楽/game/ROMs/ps1_rom
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# psx_cue_generator.sh
# 使い方: ./psx_cue_generator.sh [ディレクトリパス]  (省略時はカレントディレクトリ)

find "$binsDir" -type f -name "*.bin" -print0 2>/dev/null \
| while IFS= read -r -d '' binfile; do
    dir=$(dirname "$binfile")
    base=$(basename "$binfile")
    cuefile="${dir}/${base%.bin}.cue"

    [[ -f "$cuefile" ]] && continue

    # マルチトラックっぽいのは一旦飛ばす
    if [[ "$base" == *"(Track"* || "$base" == *Track[0-9]* ]]; then
        echo "保留: $base"
        continue
    fi

    cat > "$cuefile" << EOF
FILE "$base" BINARY
  TRACK 01 MODE2/2352
    INDEX 01 00:00:00
EOF
    echo "✅ 生成: $cuefile"
done
