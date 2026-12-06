#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=install_cmdclick2.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
PASSWORD=1621
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script



curl https://raw.githubusercontent.com/puutaro/cmdclick2/refs/heads/master/install.sh | bash
# DESKTOP_PATH="${HOME}/Desktop"
# [ ! -e "${DESKTOP_PATH}" ] && DESKTOP_PATH="${HOME}/デスクトップ"
# echo ${PASSWORD} | sudo -S cp -arvf ${DESKTOP_PATH}/share/shell/os_goods/cmdclick2/srcs/* /usr/local/bin/
# echo ${PASSWORD} | sudo -S chmod -R +x /usr/local/bin/
