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
scriptFileName=url_subl_neovim_doc.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL="https://neovintageous.github.io/reference/key-mapping#leader-mapleader"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
brave-browser \
		"$URL" &