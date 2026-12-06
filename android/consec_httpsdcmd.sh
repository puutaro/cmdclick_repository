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
scriptFileName=consec_httpsdcmd.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
readonly concurency=50
readonly cmd="$(echo "sleep 5 && date '+%H:%m:%s'" \
	| awk -v concurency="${concurency}" '{
		for (i = 0; i < concurency; i++){
			printf "%s  | sed \x27s/^/%d\t/\x27  &\n", $0, i
		}
	}END{
		print "wait"
	}')"
for i in $(seq 1)
do
bash -c "${cmd}"  | sort -n
done