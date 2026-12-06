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
scriptFileName=echo_key_to_config_table.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

enum_con="
type
layout
name
desc
list
searchBox
delete                                                                                       |
click                                                          |
longClick                                                      |
alter
" 
enum_con=$(\
	echo "${enum_con}" | awk '{
		$0 = gensub(/^[ \t]*(.*)([ \t]*)$/, "\\1", "g", $0)
		gsub(/,$/, "", $0)
		if(!$0) next
		print $0
	}'\
)

table_con=$(\
	echo "${enum_con}" | awk '{
		title = $0
		lower = tolower($0)
		print "* ["title"](#"lower")"
		print "    * ["title" args](#"lower"-args)"
		print "    * ["title" ex](#"lower"-ex)"
	}'\
) 
body=$(\
	echo "${enum_con}" | awk '{
		title = $0
		print "## "title"\n\n"
		print "## type support table for "title"\n\n"
		print "| type |  descripton |"
		print "| --------- | --------- |"
		print "| [normal](https://github.com/puutaro/CommandClick/blob/master/md/developer/configs/listIndexConfig.md#type-setting-value) |  |"
		print "| [tsvEdit](https://github.com/puutaro/CommandClick/blob/master/md/developer/configs/listIndexConfig.md#type-setting-value) |  | \n"
		print "### "title" args\n\n"
		print "### "title" ex\n\n"
	}'\
) 
cat \
	<(echo "${table_con}") \
	<(echo -e "\n\n") \
	<(echo "${body}") \
	<(echo -e "\n\n") \
| xclip -selection c
con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo -n "${con}"  | xclip -selection c

