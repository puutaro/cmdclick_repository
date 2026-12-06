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
scriptFileName=urlScrperExp.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script
set -ue

readonly EDIT_URL_LIST_PATH="/home/xbabu/Desktop/share/temp/newsUrlEditSite.tsv"
old_ifs="${IFS}"
IFS=$'\n'
readonly EDIT_URL_LIST_LIST=($(\
	cat "${EDIT_URL_LIST_PATH}"\
	| cut -f 2 \
))
case "${EDIT_URL_LIST_LIST}" in
	"") echo "One more url list"
		exit 0;;
esac
IFS="${old_ifs}"

 
python3 \
	"/home/xbabu/Desktop/share/android/fannels/urlScraper/urlScraperDir/shell/py/output.py" \
	--urls "${EDIT_URL_LIST_LIST[@]}" \
	-n "5" \
	-to "/home/xbabu/Desktop/share/temp/trans.txt" \
	-no "/home/xbabu/Desktop/share/temp/output.txt" \
	-l "jp" \
	--summary_length "300" \
	--err_log_file "/home/xbabu/Desktop/share/temp/err.txt" \
	--max_concur "5" 

	# EDIT_URL_LIST_LIST=($(\
	# 	cat "/storage/emulated/0/Documents/cmdclick/AppDir/default/urlScraperDir/edit/newsUrlEditSite.tsv"\
	# 	| cut -f 2 \
	# ));python3 \
	# 	"/storage/emulated/0/Documents/cmdclick/AppDir/default/urlScraperDir/shell/py/output.py" \
	# 	--urls "${EDIT_URL_LIST_LIST[@]}" \
	# 	-n "5" \
	# 	-to "/storage/emulated/0/Documents/cmdclick/AppDir/default/urlScraperDir/shell/temp/trans.txt" \
	# 	-no "/storage/emulated/0/Documents/cmdclick/AppDir/default/urlScraperDir/shell/output.txt" \
	# 	-l "jp" \
	# 	--summary_length "300" \
	# 	--err_log_file "/storage/emulated/0/Documents/cmdclick/AppDir/default/urlScraperDir/shell/temp/err.txt" \
	# 	--max_concur "5" 