#!/bin/bash


### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=amHtmlLaunch.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


am broadcast -a "com.puutaro.commandclick.html.launch" \
	--es title "template test" \
	--es edit_path "/storage/emulated/0/Documents/cmdclick/AppDir/default/tubePlayList" \
	--es src_path "/storage/emulated/0/Documents/cmdclick/AppDir/default/cmdclickUrlHistory" \
	--es on_click_sort "true" \
	--es filter_code "urlString.startsWith('http') && urlString.includes(\"youtube\");"

