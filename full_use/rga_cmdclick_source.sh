#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=C
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=rga_cmdclick_source.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
serchWord=CMDCLICK_USE_SHELL
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

desktop_dir="${HOME}/Desktop"
test ! -d "${desktop_dir}" && desktop_dir="${HOME}/デスクトップ"
cd ${desktop_dir}/share/shell/os_goods
rga "${serchWord}" . | grep linux | grep cmdclick | grep -v open_linux | rga "${serchWord}"
