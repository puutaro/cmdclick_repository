#!/bin/bash

### LABELING_SECTION_START
# aaa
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
		/// "agregate py step count" \
		// "find py file" \
		-c find  \
		-aFindDir "/home/haumi/デスクトップ/share/temp/exp_py_for_yomel" \
		-oFilterFileName name \
		-vOnlyPyExtend "*.py" \
		-oFilterType type \
		-vFile f \
		// "count step num by each py file" \
		-c xargs \
		-aCountCmd  --n "wc -l" \
		// "sort numerically in descending order" \
		--log \
		-c sort \
		-oNumrically n \
		-oDescendingOrder r \
		// "get only first total line" \
		--log \
		-c head \
		-oOnlyFirstLine 1 \
		// "get only step num" \
		--log \
		-c sed \
		-aSubstitute --s 's/[^0-9]//g' \
);\
echo "total ${step_num}"
