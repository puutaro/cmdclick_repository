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
scriptFileName=bkupCrUnderDirMoveForDifbk.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
curDirPath=/home/xbabu/Desktop/share/shell/os_goods/yomel
bkupCrUnderSrcDirName="chain"
bkupCrUnderDestDirName="yomel"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly CUR_DIR_PATH="$(pwd)"
readonly CUR_DIR_NAME="$(basename "${CUR_DIR_PATH}")"

if [ "${curDirPath}" != "${CUR_DIR_PATH}" ];then
	echo "curDirPath( ${curDirPath} ) is not equal CUR_DIR_PATH(${CUR_DIR_PATH})"
	exit 1
fi

aku iro -i "reweite merge list"
readonly mvbkFilePathList=$(\
	find \
	../old_${bkupCrUnderDestDirName} \
	-mindepth 6\
	-maxdepth 6\
	-type f \
	| grep "buckup_merge_list.txt.difbk.gz$" \
)
echo "${mvbkFilePathList}" \
| awk \
	-v bkupSrcDirName="${bkupCrUnderSrcDirName}" \
	-v bkupDestDirName="${bkupCrUnderDestDirName}" \
'{
	printf (\
		"zcat \x22%s\x22 | sed -e \x22s/\\/%s\\//\\/%s\\//g\x22 -e \x22s/\\/%s$/\\/%s/g\x22 | gzip > tmp.gz\n"\
		,$0, bkupSrcDirName, bkupDestDirName, bkupSrcDirName, bkupDestDirName \
	)
	print "mv tmp.gz "$0
}' | bash 

aku iro -i "# mv buckup path"

readonly mvSrcList=$(\
	find \
	../old_${bkupCrUnderDestDirName} \
	-maxdepth 6 \
	-mindepth 6\
	-type d \
)

echo "${mvSrcList}" \
| awk '{
	srcDirPath = $0
	destDirPath = $0
	gsub(/\/'${bkupCrUnderSrcDirName}'$/, "\/'${bkupCrUnderDestDirName}'", destDirPath)
	printf("mv  \x22%s\x22 \x22%s\x22\n", srcDirPath, destDirPath)
}' | bash

 # sed "s/\/${bkupCrUnderSrcDirName}$/\/${bkupCrUnderDestDirName}/"
