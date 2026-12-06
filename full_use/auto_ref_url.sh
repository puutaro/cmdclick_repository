#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="browser:CB=brave-browser!google-chrome"
setVariableTypes="outDirName:CB=admin!full_use!admin"
beforeCommand=
afterCommand=
scriptFileName=auto_ref_url.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
url="https://docs.google.com/spreadsheets/d/1gH4VCTDHb2CO3IwEftYmbalnLy9lkKX7RtS-Jz9-5gY/edit?gid=0#gid=0"
fileName=agg_okuhaku_no_katati
browser=brave-browser
outDirName=full_use
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


case "${fileName}" in
	"") 
		echo "fileName is blank"
		exit 1
		;;
esac

case "${url}" in
	"") 
		echo "url is blank"
		exit 1
		;;
esac
fileName=$(\
	basename "${fileName}"\
	| aku tr "^url"\
	| aku tr "\\.sh"\
	| aku tr "(.*)" 'url_\\1.sh'
)
readonly CMDCLICK_APP_DIR_PATH="$(dirname "${0}")"
readonly CMDCLICK_DIR_PATH="$(dirname "${CMDCLICK_APP_DIR_PATH}")"
readonly CREATE_FILE_PATH="${CMDCLICK_APP_DIR_PATH}/${fileName}"
echo "CREATE_FILE_PATH: ${CREATE_FILE_PATH}"
readonly AUTO_URC_SRC_PATH="${CMDCLICK_APP_DIR_PATH}/auto_url/auto_url_src.sh" 

cat "${AUTO_URC_SRC_PATH}"\
	| aku tr\
		 "AUTO__CREATE_FILE_NAME" \
		 "${fileName}" \
		 -t 1 \
	| aku tr\
		 "AUTO_CREATE_URL" \
		 "${url}" \
		 -t 1 \
	| aku tr\
		 "AUTO_CREATE_BROWSER_NAME" \
		 "${browser}" \
		 -t 1 \
	 > "${CREATE_FILE_PATH}"
