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
scriptFileName=aku_cut_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

src="aa\tbb\tcc\tdd\tee\naa2\tbb2\tcc2\tdd2\ee2\naa3\tbb3\tcc3\tee3\naa4\tbb4\tcc4\tee4"
echo "## src"
 echo -e "${src}"
echo "## output"
echo -e "${src}"\
 | /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
 	cut  -n  -r "1-2" -f 2- 
exit 0
echo -e "${src}"\
 | /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
 	cut  -n  -r "1-2" 
exit 0

echo -e "${src}"\
 | /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
 	cut -n  -r "1-2" 
