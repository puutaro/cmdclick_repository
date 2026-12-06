#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminal_size=MAX
terminalFocus=ON
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=url_rust_tui.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL=https://blog.logrocket.com/rust-and-tui-building-a-command-line-interface-in-rust/
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
brave-browser \
		${URL} >/dev/null 2>&1 &
