#!/bin/bash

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
scriptFileName=tar_flow.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
dir="/home/haumi/デスクトップ/share/shell/cmdclick/flow"
tarDir="/home/haumi/デスクトップ/share/temp"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
tar \
	-czvf "${tarDir}/flow.tar.gz" \
	-C /home/haumi/デスクトップ/share/shell/cmdclick flow