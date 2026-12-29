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
scriptFileName=end_trim_movie.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcPath="/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/src/民間の提言で政治が変わる！ 皇室典範改正・減税が実現 外国人政策も前進｜柳ヶ瀬裕文 倉山満 渡瀬裕哉 小川清史【救国シンクタンクLIVE】.mp4"
cutStartTime="00:30:00"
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
	| sed -r 's/(\.mp4)/_end_trim\1/' \
)"

rm -f "${destPath}"
# 最初〜途中まで
ffmpeg \
  -ss "00:00:00" \
  -to "${cutStartTime}" \
  -i "${srcPath}" \
  -c copy \
  -sn "${destPath}"
