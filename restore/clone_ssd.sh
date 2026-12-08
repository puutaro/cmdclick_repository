#!/usr/bin/env

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=clone_ssd.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
# ex /dev/sdc
srcSsd=
# ex /dev/sda
outSsd=
logPath=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
sudo ddrescue \
	-d \
	-f \
	-n "${srcSsd}" \
	"${outSsd}" \
	"${logPath}"