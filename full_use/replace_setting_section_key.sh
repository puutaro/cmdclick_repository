#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=replace_setting_section_key.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetPath="/home/xbabu/Desktop/share/shell/cmdclick"
# "$HOME/cmdclick"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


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
	| sed "s/^/sed -e 's\/terminal_on\/terminalDo\/g' -e 's\/open_where\/openWhere\/g'  -e 's\/terminal_focus\/terminalFocus\/g'  -e 's\/input_execute\/editExecute\/g' -e  's\/in_exe_dflt_vl\/setVariableTypes\/g'  -e 's\/before_command\/beforeCommand\/g' -e 's\/after_command\/afterCommand\/g'  -e 's\/sh_file_name\/scriptFileName\/g' -i /" )"
bash -c "${replace_cmd}"