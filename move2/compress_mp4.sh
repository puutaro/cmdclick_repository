#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
# setVariableTypes="srcMp4Path:FL="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=compress_mp4.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcMp4Path=/home/haumi/デスクトップ/share/move2images_svc/move2images_pages/videos/動画2セリフ割画像集サービス立ち上げ.mp4
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue

case "${1:-}" in
	"");;
	*)
		srcMp4Path="${1}"
		;;
esac

if [ ! -e "${srcMp4Path}" ]; then
	echo "not exist srcMp4Path: ${srcMp4Path}"
	exit 1
fi
readonly COMPRESS_DIR_NAME="compress"
exec_compress(){
	local srcPath="${1}"
	local compressPath="${2}"
	if [ -f "${compressPath}" ];then
		rm -f "${compressPath}"
	fi
	ffmpeg \
		-nostdin \
		-hwaccel vaapi \
		-hwaccel_device /dev/dri/renderD128 \
		-i "${srcPath}" \
		-vf 'format=nv12,hwupload' \
		-c:v hevc_vaapi \
		-rc_mode VBR \
		-b:v 2M \
		-maxrate 4M \
		-c:a copy \
	"${compressPath}"
	# ffmpeg \
	# 	-hwaccel vaapi \
	# 	-hwaccel_device /dev/dri/renderD128 \
	# 	-i "${srcPath}" \
	# 	-vf 'format=nv12,hwupload' \
	# 	-c:v hevc_vaapi \
	# 	-rc_mode VBR \
	# 	-b:v 3M \
	# 	-maxrate 6M \
	# 	-c:a copy \
	# "${compressPath}"
		# 	② ファイルサイズを「半分」にする（容量優先：約50%削減）
		# 元動画からガッツリ容量を削りたい場合の標準的な設定です。
		# -b:v 2M（目標：2Mbps）
		# -maxrate 4M（最大：4Mbps）
		# 💡 F1のカメラが激しく動くシーンや、細かい観客席の描写で少しモヤっとする（ディテールが甘くなる）可能性がありますが、スマホやタブレットで見る分には十分な画質です。
		}
				# -vf format=yuv420p,hwupload\

			# -vf 'format=nv12|vaapi,hwupload'\

gen_compress_dir_and_mp4path(){
	local srcMp4PathArg="${1}"
	local compressFileName="$(basename "${srcMp4PathArg}" | sed 's/\.mp4$/_compress.mp4/')"
	local compressDirPath="$(dirname "${srcMp4PathArg}")/${COMPRESS_DIR_NAME}"
	mkdir -p "${compressDirPath}"
	local compressMp4Path="${compressDirPath}/${compressFileName}"
	echo "${compressMp4Path}"
}
compress(){
	local srcPathArg="${1}"
	echo "## compress.. ${srcPathArg}" | aku iro
	compress_mp4_path=$(\
		gen_compress_dir_and_mp4path\
			"${srcPathArg}"
	)
	echo "output ${compress_mp4_path}" \
	| aku iro "blue"
	exec_compress \
		"${srcPathArg}" \
		"${compress_mp4_path}"

}

if [ -f "${srcMp4Path}" ];then
	compress \
		"${srcMp4Path}"
	exit 0
fi

echo "### dir mode" | aku iro "color:blue,bold"
# echo "src ${srcMp4Path}"
# echo "--"
srcMp4Paths=$(\
	find "${srcMp4Path}" \
		-type f \
		-maxdepth 1\
	| grep '\.mp4$'\
)
# echo "${srcMp4Paths}"
# exit 0

readonly total_times="$(\
	echo "${srcMp4Paths}" \
	| wc -l\
)"
times=1
for srcPath in ${srcMp4Paths}
do
	echo "## [${times}/${total_times}] compress.. ${srcPath}" \
	| aku iro
	compress \
		"${srcPath}"
	times=$((${times} + 1))
done
# ffmpeg \
# 	-i "${srcMp4Path}" \
# 	-vcodec libx265 \
# 	-crf 28 -preset slower \
# 	-acodec copy \
# 	"${compressMp4Path}"
