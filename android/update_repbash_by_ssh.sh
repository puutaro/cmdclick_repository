#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="addressSuffix:NUM=!2..100!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=update_repbash_by_ssh.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
addressSuffix=2
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
readonly address_prefix="192.168.0"
readonly ssh_address="${address_prefix}.${addressSuffix}"
readonly user_name="cmdclick"

readonly cmd_con="
curl -L https://github.com/puutaro/repbash/releases/download/0.0.1/repbash-0.0.1-arm64 > repbash
usrlocalbin_repbash='/usr/local/bin/repbash'
sudo mv repbash \"\${usrlocalbin_repbash}\"
sudo chmod +x \"\${usrlocalbin_repbash}\"
ls -l \"\${usrlocalbin_repbash}\"
"

sshpass -p "${user_name}" \
	ssh -p 10022 "${user_name}@${ssh_address}" "${cmd_con}"
