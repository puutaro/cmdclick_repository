#!/usr/bin/env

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
scriptFileName=unzip_odt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcOdt=/home/xbabu/デスクトップ/share/rossa_restore/rtest/temp/f5488625296_TEXT.odt
outDir=/home/xbabu/デスクトップ/share/rossa_restore/rtest/temp/test
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
unzip \
	"${srcOdt}" \
	-d "${outDir}"
