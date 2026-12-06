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
scriptFileName=tet2.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


echoo(){
	local con="${1}"
	while :
	do
		sleep 1
		echo "${con}"
	done
}

func1(){
	echoo 11-1 &
	echoo 11-2 &
	wait
}

func2(){
	echoo 22-1
	wait
}

func1 &
func2 &
echo --
wait
echo --

exit 0