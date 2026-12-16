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
scriptFileName=first_trim_mp4.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcPath=/home/xbabu/デスクトップ/bigshare/娯楽/move/ero_move/キレかわ清楚の女子●生を我慢できずにメチャクチャ痴●してやったら…彼氏よりも俺のテクの虜に_浅野こころ/キレかわ清楚の女子●生を我慢できずにメチャクチャ痴●してやったら…彼氏よりも俺のテクの虜に_浅野こころ_0000_today_022500_20260421070551_20260421_070551_pressss.mp4
cutStartTime="02:00:00"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

if [ ! -f "${srcPath}" ];then
    echo "srcPath not found: ${srcPath}"
    exit 1
fi
case "$(echo "${cutStartTime}" | grep -E "^[0-9][0-9]:[0-9][0-9]:[0-9][0-9]$")" in
    "") echo "cutStartTime is not correct :${cutStartTime}"
        exit 1
    ;;
esac
readonly destPath="$(\
    echo "${srcPath}"\
    | sed -r 's/(\.mp4)/_first_trim\1/' \
)"

rm -f "${destPath}"

readonly ffmpeg_cmd="ffmpeg"

${ffmpeg_cmd} \
    -ss "${cutStartTime}" \
    -i "${srcPath}" \
    -c copy \
    "${destPath}"