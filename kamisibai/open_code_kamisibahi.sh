#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="prj:STXT="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=open_code_kamisibahi.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
prj=/home/xbabu/デスクトップ/share/shell/cmdclick/kamisibai/kamisibaiDir2
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

source "${HOME}/venv/bin/activate"

cd "${prj}"
code .
