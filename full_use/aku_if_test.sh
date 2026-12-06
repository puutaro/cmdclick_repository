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
scriptFileName=aku_if_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

src="aa1\tbb1\tcc1\tdd1\naa2\tbb2\tcc2\tdd2\naa3\tbb3\tcc3\tdd3\naa4\tbb4\tcc4\tdd4"
echo "## src"
echo -e "${src}"
echo "con"

ps aux\
| grep android\
|/home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku apl \
	"kill -9 @{2}"\
	-d ' ' \
	-f 2 \
	| grep -v aku 

exit 0	
echo -e "${src}" \
|/home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku apl \
	-i "aa" \
	"echo AA@{2}"\
	-d '\t' \
	-r 2-3 -r 1-3 \
	-f 2-3 -n 

exit 0	
echo -e "${src}" \
|/home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku apl \
	-i "aa" \
	"sed s/^/pre@{2}/"\
	-d '\t' \
	-r 2-3 -r 1-3 \
	-f 2-3 -n 

exit 0	
echo -e "${src}" \
|/home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku apl \
	'.*'\
	"sed s/^/pre@{2}/"\
	-d '\t' \
	-r 2-3 -r 1-3 \
	-f 2-3 -n 