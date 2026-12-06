#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=apply!restore"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=applyPatch.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=apply
patchTextPath=/home/xbabu/Desktop/share/shell/os_goods/yomel/patch.txt
rootDirPath=/home/xbabu/Desktop/share/shell/os_goods/yomel
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


if [ ! -f $"${patchTextPath}" ];then
	echo "patchTextPath not exist : ${patchTextPath}"
	exit 1
fi
if [ ! -d $"${rootDirPath}" ];then
	echo "rootDirPath not exist : ${rootDirPath}"
	exit 1
fi

cd "${rootDirPath}"
# 1. 改行コードを LF に統一 (CRLF対策)
tr -d '\r' \
	< "${patchTextPath}" \
	> "${patchTextPath}.tmp" \
	&& mv "${patchTextPath}.tmp" "${patchTextPath}"

sed -i \
    -e 's/\xC2\xA0/ /g' \
    -e 's/\xE3\x80\x80/ /g' \
    "${patchTextPath}" 

case "${mode}" in
	apply)
		patch -p1 < "${patchTextPath}"
		;;
	restore)
		patch -p1 -R < "${patchTextPath}"
		;;
esac
