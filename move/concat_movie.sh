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
scriptFileName=concat_movie.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcPath1=/mnt/bigvol/bigshare/娯楽/move/variety2/Ｎスペ-電子立国/Ｎスペ-電子立国_0000_today_090000_20260726101219_20260726_101219.mp4
srcPath2=/mnt/bigvol/bigshare/娯楽/move/variety2/Ｎスペ-電子立国/Ｎスペ-電子立国after_0000_today_040000_20260726160249_20260726_160249_end_trim.mp4
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# ffmpeg -i input.mp4 -filter_complex \
# "[0:v]trim=end='01\:02\:15',setpts=PTS-STARTPTS[v1]; \
#  [0:a]atrim=end='01\:02\:15',asetpts=PTS-STARTPTS[a1]; \
#  [0:v]trim=start='02\:12\:43',setpts=PTS-STARTPTS[v2]; \
#  [0:a]atrim=start='02\:12\:43',asetpts=PTS-STARTPTS[a2]; \
#  [v1][a1][v2][a2]concat=n=2:v=1:a=1" \
# -c:v libx264 -crf 23 -preset veryfast output.mp4
if [ ! -f "${srcPath1}" ];then
	echo "srcPath1 not found: ${srcPath1}"
	exit 1
fi
if [ ! -f "${srcPath2}" ];then
  echo "srcPath2 not found: ${srcPath2}"
  exit 1
fi
readonly destPath="$(\
	echo "${srcPath1}"\
	| sed -r 's/(\.mp4)/_concat\1/' \
)"
readonly outputDir="$(dirname "${destPath}")"
readonly designTxtPath="${outputDir}/design.txt"

rm -f "${destPath}"

cat \
  <(echo "file '${srcPath1}'") \
  <(echo "file '${srcPath2}'") \
| sed 's/file $//g'\
| sed '/^$/d' \
  > "${designTxtPath}"

ffmpeg \
  -f concat \
  -safe 0 \
  -i ${designTxtPath} \
  -c copy "${destPath}"

rm -f "${designTxtPath}"
