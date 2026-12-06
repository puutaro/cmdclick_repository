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
scriptFileName=replace_shellfilename_scriptfilenam.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetPath="/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository"
# "/home/xbabu/Desktop/share/shell/cmdclick"
# "$HOME/cmdclick"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


parent_dir_path="/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository"
# "$(dirname "$(dirname "$0")")"
sed_current_file_path="${0//\//\\\/}" 
replace_file_con="$(\
	find "${parent_dir_path}" \
		-type f \
		-name '*.sh' \
			-or -name '*.js'  \
	| grep -v "${0}" \
)"

replace_cmd="$(echo "${replace_file_con}" \
	| sed -r 's/(.*)/"\1"/' \
	| sed "s/^/sed -e 's\/setReplaceVariable\/setReplaceVariables\/g' -i /" )"
bash -c "${replace_cmd}"
