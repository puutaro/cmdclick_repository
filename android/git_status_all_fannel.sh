#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=git_status_all_fannel.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
fannelName=clipFormatMaker
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script

fannelsDir="${HOME}/Desktop/share/android/fannels"
for fannel_dir_path in $(find "${fannelsDir}" -type d -mindepth 1 -maxdepth 1)
do
	echo "## ${fannel_dir_path}"
	cd "${fannel_dir_path}"
	echo "## git status"
	git status
	echo "## git diff --stat master origin/master"
	git --no-pager diff --stat master origin/master
done
