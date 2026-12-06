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
scriptFileName=create_next_app.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
cd "/home/xbabu/Desktop/share/move2images_svc/page_by_ts"
if [ ! -d "${lp}" ];then
	echo "already exist lp dir"
	exit 0
fi
npx create-next-app@latest lp --ts --tailwind --eslint --app --src-dir --import-alias "@/*"
