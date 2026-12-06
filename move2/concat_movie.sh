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
srcPath1=/mnt/bigvol/bigshare/娯楽/move/ero_move/林田百加/林田百加–またガール_0000_today_022400_20260716181956_20260716_181956.mp4
srcPath2=/mnt/bigvol/bigshare/娯楽/move/ero_move/林田百加/林田百加–またガールafter_0000_today_152400_20260716210302_20260716_210302.mp4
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
