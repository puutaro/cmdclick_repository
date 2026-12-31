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
scriptFileName=less_cardConfigJsons.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
target_dir=/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/kami_whisper/20261231/【緊急収録】米軍がキューバ攻撃、トランプの本当の狙いは…元陸将「第2弾あると思います」小川清史_60min/scenes/scene_01
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

if [ ! -d "$target_dir" ]; then
    echo "Directory not found: $target_dir" >&2
    exit 1
fi

{
    for card_dir in "$target_dir"/*; do
        [ -d "$card_dir" ] || continue
        card_id="${card_dir##*/}"
        json_file="${card_dir}/card_config.json"

        printf '%s\n' "$card_id"
        if [ -f "$json_file" ]; then
            if command -v jq >/dev/null 2>&1; then
                jq . "$json_file" 2>/dev/null || cat "$json_file"
            else
                cat "$json_file"
            fi
        else
            printf '(card_config.json not found)\n'
        fi
        printf '\n'
    done
} | less -R
