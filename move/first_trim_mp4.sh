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
srcPath=/mnt/bigvol/bigshare/娯楽/move/tokusatu_plit/ウルトラマンメビウス/ウルトラマンメビウス_1_48t1630_0000_today_503500_20260703200621_20260703_200621.mp4
cutStartTime="14:59:50"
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
# 最初〜途中まで
readonly ffmpeg_cmd="${HOME}/d_pkg/ryzen_ffmpeg/bin/ffmpeg"
# 他のエンコーダーとの競合を防ぐ（念のため）
export LD_LIBRARY_PATH="/home/haumi/d_pkg/ryzen_ffmpeg/ffmpeg_build/lib:${LD_LIBRARY_PATH:-}"

export AMD_DEBUG=nonoct
export LIBVA_DRIVER_NAME=radeonsi

${ffmpeg_cmd} \
    -ss ${cutStartTime} \
    -init_hw_device vaapi=amd_gpu:/dev/dri/renderD128 \
    -filter_hw_device amd_gpu \
    -i "${srcPath}" \
    -vf "format=nv12,hwupload" \
    -c:v h264_vaapi \
    -rc_mode CQP \
    -global_quality 20 \
    -c:a aac \
    -b:a 192k \
    -af "aresample=async=1" \
    "${destPath}"
