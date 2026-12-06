#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=ON
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=yomel_demo.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


step_num=$(\
	yomel \
		title "agregate py step count" \
		stage "find py file" \
		-cmd find  \
		--argFindDir "/home/haumi/デスクトップ/share/temp/exp_py_for_yomel" \
		--optFilterFileName name \
		--valOnlyPyExtend "*.py" \
		--optFilterType type \
		--valFile f \
		stage "count step num by each py file" \
		-cmd xargs \
		--argCountCmd  --n "wc -l" \
		stage "sort numerically in descending order" \
		--log \
		-cmd sort \
		--optNumrically n \
		--optDescendingOrder r \
		stage "get only first total line" \
		--log \
		-cmd head \
		--optOnlyFirstLine 1 \
		stage "get only step num" \
		--log \
		-cmd sed \
		--argSubstitute --s 's/[^0-9]//g' \
);\
echo "total ${step_num}"
