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
scriptFileName=trim_movie.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcPath=/home/xbabu/デスクトップ/bigshare/娯楽/move/ero_move/キレかわ清楚の女子●生を我慢できずにメチャクチャ痴●してやったら…彼氏よりも俺のテクの虜に_浅野こころ/キレかわ清楚の女子●生を我慢できずにメチャクチャ痴●してやったら…彼氏よりも俺のテクの虜に_浅野こころ_0000_today_022500_20260421070551_20260421_070551_pressss.mp4
cutStartTime="02:00:00"
cutEndTime="02:24:00"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# ffmpeg -i input.mp4 -filter_complex \
# "[0:v]trim=end='01\:02\:15',setpts=PTS-STARTPTS[v1]; \
#  [0:a]atrim=end='01\:02\:15',asetpts=PTS-STARTPTS[a1]; \
#  [0:v]trim=start='02\:12\:43',setpts=PTS-STARTPTS[v2]; \
#  [0:a]atrim=start='02\:12\:43',asetpts=PTS-STARTPTS[a2]; \
#  [v1][a1][v2][a2]concat=n=2:v=1:a=1" \
# -c:v libx264 -crf 23 -preset veryfast output.mp4
if [ ! -f "${srcPath}" ];then
	echo "srcPath not found: ${srcPath}"
	exit 1
fi
case "$(echo "${cutStartTime}" | grep -E "^[0-9][0-9]:[0-9][0-9]:[0-9][0-9]$")" in
    "") echo "cutStartTime is not correct :${cutStartTime}"
        exit 1
    ;;
esac
case "$(echo "${cutEndTime}" | grep -E "^[0-9][0-9]:[0-9][0-9]:[0-9][0-9]$")" in
    "") echo "cutEndTime is not correct :${cutEndTime}"
        exit 1
    ;;
esac
readonly destPath="$(\
	echo "${srcPath}"\
	| sed -r 's/(\.mp4)/_trim\1/' \
)"
readonly tempDir="$(dirname "${destPath}")/tmp"
rm -rf "${tempDir}"
mkdir -p "${tempDir}"
readonly tempPath1="${tempDir}/part1.mp4"
readonly tempPath2="${tempDir}/part2.mp4"
readonly designTxtPath="${tempDir}/design.txt"

echo "${destPath}"
rm -f "${destPath}"

readonly lastStartTime=$(\
  echo "${cutEndTime}" \
  | awk -F: '{s=$1*3600+$2*60+$3-10; printf "%02d:%02d:%02d\n", s/3600, (s%3600)/60, s%60}'\
)
# 最初〜途中まで
ffmpeg \
  -ss "00:00:00" \
  -to "${cutStartTime}" \
  -i "${srcPath}" \
  -c copy \
  -sn "${tempPath1}"
# 〜最後まで
ffmpeg \
  -ss "${lastStartTime}" \
  -i "${srcPath}" \
  -c copy \
  -sn "${tempPath2}"

cat \
  <(echo "file '${tempPath1}'") \
  <(echo "file '${tempPath2}'") \
| sed 's/file $//g'\
| sed '/^$/d' \
  > "${designTxtPath}"

ffmpeg \
  -f concat \
  -safe 0 \
  -i ${designTxtPath} \
  -c copy "${destPath}"

rm -rf "${tempDir}"

# # VA-API を使用した高速エンコード例
# ffmpeg -vaapi_device /dev/dri/renderD128 \
#   -i "${srcPath}" \
#   -filter_complex \
#   "[0:v]trim=end='01\:00\:00',setpts=PTS-STARTPTS[v1]; \
#    [0:a]atrim=end='01\:00\:00',asetpts=PTS-STARTPTS[a1]; \
#    [0:v]trim=start='01\:15\:00',setpts=PTS-STARTPTS[v2]; \
#    [0:a]atrim=start='01\:15\:00',asetpts=PTS-STARTPTS[a2]; \
#    [v1][a1][v2][a2]concat=n=2:v=1:a=1[v_soft][a]; \
#    [v_soft]format=nv12,hwupload[v]" \
#   -map "[v]" \
#   -map "[a]" \
#   -c:v h264_vaapi \
#   "${destPath}"
