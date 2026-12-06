#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=lxc_up_thunar.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
MACHINE=cbabu
USER=xbabu
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script

LXC_CMD="lxc exec cbabu -- sudo --user xbabu bash -c"


kill_current_process(){
	local sed_current_file_process="${1}"
	test -n "${sed_current_file_process}" \
	&& ${LXC_CMD} "kill ${sed_current_file_process}" \
	|| e=$?
}

sed_current_file_process(){
	sed -r 's/(^sed_current_file_process)\=.*/\1='${CURRENT_FILE_PROCESS}'/g' \
			-i "${0}"
}
sed_current_file_process=4885
kill_current_process "${sed_current_file_process}"
unset -v sed_current_file_process


lxc exec $MACHINE -- sudo --user $USER thunar &
CURRENT_FILE_PROCESS=$(\
	${LXC_CMD} "ps aux" \
	| awk '($0 ~ "thunar" && $0 ~ "^xbabu" ){ print $2}'\
)
sed_current_file_process