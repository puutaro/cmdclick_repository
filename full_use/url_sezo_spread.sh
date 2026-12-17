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
scriptFileName=url_sezo_spread.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL=https://docs.google.com/spreadsheets/d/1j4sMDx5ZlIyZwaKGFTtEaJJZbCF6gUVaBBHDaPqJC9o/edit?gid=0#gid=0
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
brave-browser 		${URL} >/dev/null 2>&1 &
