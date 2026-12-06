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
scriptFileName=save_cmdclick.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
COMMENT="kamisibai copy"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue
desktop="デスクトップ"
if \
	yomel \
		--log \
		/// "judge not include desktop" \
		// "pass fle path" \
		-c echo \
		-a "${0}" \
		// "invert grep by desktop" \
		-c grep \
		-oInvertMatchByQuiet vq \
		-aKeyword "/${desktop}/" \
	; then
	desktop="Desktop"
fi
readonly desktop
readonly cmdclick_path="${HOME}/${desktop}/share/shell/cmdclick"
cd "${cmdclick_path}"

CURRENT_DATE="$(date '+%Y/%m/%d %H:%M:%S')"

difbk bk "[CMDCLICK] ${CURRENT_DATE} save ${COMMENT}" -ln
