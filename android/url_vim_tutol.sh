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
scriptFileName=url_vim_tutol.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL="https://qiita.com/jnchito/items/57ffda5712636a9a1e62"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
brave-browser\
		${URL} >/dev/null 2>&1 &
