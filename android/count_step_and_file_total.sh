#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes="searchPath:CB=${HOME}/Desktop/share/shell/os_goods/commandclick-repository/fannel/fileManagerDir!${HOME}/Desktop/share/android/CommandClick/app/src/main/java/com/puutaro/commandclick!${HOME}/Desktop/share/android/fannels/ttsPlayer/ttsPlayerDir!/home/xbabu/Desktop/share/android/fannels/preference"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=count_step_and_file_total.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
searchPath=${HOME}/Desktop/share/android/CommandClick/app/src/main/java/com/puutaro/commandclick
# "/home/xbabu/Desktop/share/android/fannels/newsSpeecher"
# "${HOME}/Desktop/share/shell/os_goods/commandclick-repository/fannel/newsSpeecherDir"
# "${HOME}/Desktop/share/shell/os_goods/commandclick-repository/fannel/fileManagerDir"
# "${HOME}/Desktop/share/android/CommandClick/app/src/main/java/com/puutaro/commandclick"
# "/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/fannel/powerPokerDir/html"

### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
file_num=$(\
	fd -t f . "${searchPath}" \
	| wc -l\
)

step_num=$(\
	fd -t f . "${searchPath}" \
	| sed -r 's/(.*)/cat "\1" | wc -l/' \
	| bash -c "$(cat)" \
	| awk '{a[0]+=$1}END{print a[0]}'\
)

echo -e "step_num:\t${step_num}"
echo -e "file_num:\t${file_num}"
case "${file_num}" in "0") return ;;esac
echo -e "avr step num:\t$(( ${step_num} / ${file_num} ))"
