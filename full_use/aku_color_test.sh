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
scriptFileName=aku_color_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script



src="aa\tbb\tcc\tdd\tee\naa2\tbb2\tcc2\tdd2\ee2\naa3\tbb3\tcc3\tee3\naa4\tbb4\tcc4\tee4"
 echo -e "${src}" \
|  /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
 	iro \
 	under,color:lazure,bold \
 	 \
 	-d '\t'  -r 4 \
|  /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
 	iro \
 	under,color:lazure,bold \
 	"(aa)" \
 	-d '\t' -f 0  \
 	|  /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
 	iro \
 	under,color:green,bold,back:dazure \
 	"(dd)" \
 	-d '\t'   
# |  /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
#  	iro \
#  	under,color:lazure,bold \
#  	 \
#  	-d '\t'  -r 2\
#  	-f 0
 	# -r 1-3  \
 	# -f 2-4 \

