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
scriptFileName=AUTO__CREATE_FILE_NAME
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL="AUTO_CREATE_URL"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
AUTO_CREATE_BROWSER_NAME \
		${URL} >/dev/null 2>&1 &
