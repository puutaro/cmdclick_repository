#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="addressSuffix:NUM=!2..255!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=ssh_to_phone.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
addressSuffix=241
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
readonly address_prefix="192.168.0"
readonly ssh_address="${address_prefix}.${addressSuffix}"
readonly user_name="cmdclick"

sshpass -p "${user_name}" \
	ssh -p 10022 "${user_name}@${ssh_address}"
