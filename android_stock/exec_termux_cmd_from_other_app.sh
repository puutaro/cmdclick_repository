#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminal_size=MAX
terminalFocus=ON
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=exec_termux_cmd_from_other_app.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL=https://github.com/termux/termux-app/issues/440
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
brave-browser \
		${URL} >/dev/null 2>&1 &
