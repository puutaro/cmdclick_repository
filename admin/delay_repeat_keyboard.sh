#!/bin/bash

### LABELING_SECTION_START
# ubuntu2404「ば」が「b」となる問題問題
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=check!set"
setVariableTypes="repaatDlay:NUM=!1..1000!1"
setVariableTypes="repeatRate:NUM=!1..100!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=delay_repeat_keyboard.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
# リピート間隔は、リピートが開始された後、同じ文字が連続で入力される速さです。
repaatDlay=600
# リピート遅延は、キーを押し始めてから、その文字が自動的に連続入力（リピート）されるようになるまでの時間です。
repeatRate=20
mode=set
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
case ${mode} in
	check)
		xset q | grep repeat
		;;
	set)
		xset r rate ${repaatDlay} ${repeatRate}
		xset q | grep repeat
		;;
esac
