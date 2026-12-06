#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminalFocus=ON
editExecute=ONCE
setVariableTypes="urlNum:NUM=!2..100!1"
setVariableTypes="dirPath:CB=/storage/emulated/0/Documents/cmdclick/AppDir/default/!/home/cmdclick"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=launch_fm_android.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
urlNum=2
dirPath=/storage/emulated/0/Documents/cmdclick/AppDir/default/
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

url="http://192.168.0.${urlNum}:10201/files${dirPath}"
brave-browser "${url}"
