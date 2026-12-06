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
scriptFileName=dismiss_null_checker.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
readonly seek_dir="/home/xbabu/Desktop/share/android/CommandClick/app/src/main/java"

find -regextype posix-extended -regex ".*\.(kt)" \
| awk -v seek_dir="${seek_dir}" '{
	printf "rga \x22\\.dismiss\\(\\)\x22 --color ansi --no-heading -B 2 -A 2 \x22%s\x22 | awk -v con=\x22$(cat)\x22 \x27BEGIN{ if(con && con !~ /= null/){print \x22\x1b[1;38;5;20m%s\x1b[0m\x22;print con}}\x27 \n", $0, $0
}' | bash | less -XR
# | bash
exit 0
readonly dissmiss_grep_con=$(\

	rga "\.dismiss\(\)" \
	--color ansi \
	--heading \
	-B 2 -A 2 \
	"${seek_dir}") 

echo "${dissmiss_grep_con}" | grep "= null"