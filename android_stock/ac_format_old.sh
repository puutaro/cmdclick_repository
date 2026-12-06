#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=ac_format_old.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
acPath=/home/xbabu/Desktop/share/android/fannels/quickStartShell/quickStartShellDir/systemJs/onAutoExec.js
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
format_ac_con=$(\
	cat "${acPath}" \
	 | awk '{
	 	gsub(/^[ \t]+/, "", $0)
	 	gsub(/[ \t]+$/, "", $0)
	 	$0 = gensub(/(^[^|?].*)/, "\t\t\\1","g",$0)
	 	$0 = gensub(/(^\?.*)/, "\t\\1","g",$0)
	 	$0 = gensub(/([ \t]+\/\/js\/action)/, "\\1","1",$0)
	 	print $0
	 }'\
 ) 
sleep 0.1
echo "${format_ac_con}" \
	> "${acPath}"
