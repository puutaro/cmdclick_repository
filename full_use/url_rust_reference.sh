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
scriptFileName=url_rust_reference.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL=https://doc.rust-lang.org/book/ch10-02-traits.html
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
brave-browser \
		${URL} >/dev/null 2>&1 &
