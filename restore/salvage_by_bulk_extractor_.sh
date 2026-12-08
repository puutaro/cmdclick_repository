#!/usr/bin/env

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="!1..20!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=salvage_by_bulk_extractor_.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
newOutDirPath=/media/xbabu/video/bulk_extactor_bk/bk
imgPath=/media/xbabu/srcimg/haumi_img/haumi.img
coreNum=6
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

bulk_extractor \
	-o "${newOutDirPath}" \
	-j ${coreNum} \
	"${imgPath}"
