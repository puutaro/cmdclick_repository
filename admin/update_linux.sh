#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=update_linux.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
PASSWORD=1621
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


DESKTOP_PATH="${HOME}/Desktop"
[ ! -e "${DESKTOP_PATH}" ] && DESKTOP_PATH="${HOME}/デスクトップ"
echo ${PASSWORD} | sudo -S apt update -y 
echo ${PASSWORD} | sudo -S apt upgrade -y