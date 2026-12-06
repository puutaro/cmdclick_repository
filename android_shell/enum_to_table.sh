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
scriptFileName=enum_to_table.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
echo '
LIST_DIR("listDir"),
        PREFIX("prefix"),
        SUFFIX("suffix"),
        FILTER_SHELL_PATH("filterShellPath"),
        EDIT_BY_DRAG("editByDrag"),
        SORT_TYPE("sortType"),
        COMP_PATH("compPath"),
        ON_REVERSE_LAYOUT("onReverseLayout"),
        ON_ONLY_EXIST_PATH("onOnlyExistPath"),
' | awk '{
		sub(/^[ \t]+/, "", $0)
		sub(/[ \t]+$/, "", $0)
		sub(/^[a-zA-Z0-9_]+\(\x22/, "", $0)
		sub(/\x22\),$/, "", $0)
		if(!$0) next
		print "| `"$0"` |  |"
	}'  | xclip -selection c
con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo -n "${con}"  | xclip -selection c


