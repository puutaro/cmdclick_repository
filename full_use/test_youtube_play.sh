#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=test_youtube_play.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
VIDEO_QUALITY=360
VIDEO_URL=$1
if [ ! -z $2 ]; then
	VIDEO_QUALITY=$1
	VIDEO_URL=$2
fi
youtube-dl -f "best[height=$VIDEO_QUALITY]" $VIDEO_URL -o - | mpv -