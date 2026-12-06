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
scriptFileName=url_agg_okuhaku_no_katati.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL="https://docs.google.com/spreadsheets/d/1gH4VCTDHb2CO3IwEftYmbalnLy9lkKX7RtS-Jz9-5gY/edit?gid=227716301#gid=227716301"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
brave-browser 		${URL} >/dev/null 2>&1 &
