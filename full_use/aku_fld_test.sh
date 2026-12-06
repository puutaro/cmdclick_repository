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
scriptFileName=aku_fld_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
cat "/home/xbabu/Desktop/share/shell/cmdclick/data/curl_table_data.sh"\
|  /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku fld \
 -l 1 -i 3 -c 3 -p  -g #-b "\\nIndexs @{NR}\\n" #-p -g 
 # -p '\033[1;32m' -s '\033[0m' -d ' ' 