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
scriptFileName=cat_report_tables.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
cat /home/xbabu/Desktop/share/shell/cmdclick/play/extract_table/report_src.txt \
| awk '{
	$0 = gensub(/^[ \t]*(.*)[ \t]*$/, "\\1", "g", $0)
	if(!$0) next
	if($0 ~ /^-/) next
	gsub(/\t.*/, "", $0)
	sub(/\/$/, "", $0)
	sub(/edashreport_db\./, "", $0)
	print $0
	}' \
	> /home/xbabu/Desktop/share/shell/cmdclick/play/extract_table/report.txt