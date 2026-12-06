#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="sharpDeepNum:NUM=!3..10"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=create_table_from_con.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mdPath=/home/xbabu/Desktop/share/android/CommandClick/md/developer/configs/listIndexConfig.md
sharpDeepNum=6
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


four_blank="    " 
cat "${mdPath}" \
| awk \
	-v four_blank="${four_blank}"\
	-v sharpDeepNum="$((${sharpDeepNum} + 1))" '
function repeat(n){
    for(i=1;i<=n;i++) s = s "#";
    return s;
}
{
	if($0 !~ /^#/) next
	if($0 ~ /^# /) next
	escape_sharps_regex = "^[#]{"sharpDeepNum",}"
	if($0 ~ escape_sharps_regex) next
	sharps = gensub(/^([#]+).*/, "\\1", "g", $0)
	blanks=""
	for (i=0; i<length(sharps)-2; i++){
		blanks = blanks""four_blank
	}
	title = gensub(/^[#]+[ ]+/, "", "g", $0)
	ref = tolower(title)
	gsub(/[ ]/, "-", ref)
	print blanks"* ["title"](#"ref")"
}'\
| xclip -selection c
readonly con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo -n "${con}"  | xclip -selection c
