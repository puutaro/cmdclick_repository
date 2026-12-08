#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="targetDir:STXT="
setVariableTypes="word:STXT="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=odt_grep.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetDir=/home/xbabu/デスクトップ/rshare/restore_work/outtzodt_by_ups
word=可愛い子ちゃん
beforeAfter=5
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

find "${targetDir}" -type f -name "*.odt" -exec sh -c '
    for f do
        unzip -p "$f" content.xml 2>/dev/null \
            | sed "s/<[^>]*>/\n/g" \
            | grep -v "^$" \
            | rga --color=always -A '"${beforeAfter}"' -B '"${beforeAfter}"' -- "'"${word}"'" \
            | sed "1i === $f ==="
    done
' _ {} + \
| less -R
