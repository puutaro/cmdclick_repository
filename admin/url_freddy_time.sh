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
scriptFileName=url_freddy_time.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL="https://worker.hajimari.works/stamping"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

/usr/bin/google-chrome-stable "https://f.ieyasu.co/freddy/login/" &
sleep 2 && xdotool key tab && xdotool key tab && xdotool key Return
