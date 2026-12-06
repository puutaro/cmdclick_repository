#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=ON
editExecute=ONCE
setVariableTypes="fileName:CB=curl_table_data.sh!credit_data_src.sh"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=view_table_data_file.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
fileName=curl_table_data.sh
colNum=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly data_src_dir_path="/home/xbabu/Desktop/share/shell/cmdclick/data"
cd "${data_src_dir_path}"
readonly data_file_path="${data_src_dir_path}/${fileName}"
touch "${data_file_path}"
cat "${data_file_path}" \
| aku cut -f "${colNum}" \
| aku fep -o '\t' \
| column -s $'\t' -t
