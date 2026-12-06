#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="delay:NUM=!1..100!1"
setVariableTypes="quality:NUM=!1..100!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=create_gif_from_png.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
delay=80
quality=100
scale="400x800"
# "1100x2200"
# "400x800"
outPath="/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/folda/folda_sumaho3.gif"
# "/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/c_rex/demo/demo.gif"
# "/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/folda/folda_sumaho2.gif"
# "/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/internet.gif"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
if [ -d "${outPath}" ]; then
	outPath="${outPath}/gif.gif"
fi

readonly pngListPath="/home/xbabu/Desktop/share/shell/cmdclick/android/png_list.sh"
readonly pngListArg=$(cat "${pngListPath}" | awk '{
	gsub(/^[ \t]+/, "", $0)
	gsub(/[ \t]+$/, "", $0)
	if(!$0) next
	if($0 ~ /^#/) next
	printf "\x22%s\x22 ", $0
}')
awk -v pngListArg="${pngListArg}" \
'BEGIN{
	printf "convert "
	printf "-delay '${delay}' "
	printf "-loop 0 "
	printf pngListArg
	printf "-quality '${quality}' "
	# printf "-coalesce -depth 4  -fuzz 2%  "
	printf "-scale \x22'${scale}'\x22 \x22'${outPath}'\x22"
}' | bash
