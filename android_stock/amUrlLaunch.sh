#!/bin/bash


### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=amUrlLaunch.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


am broadcast -a "com.puutaro.commandclick.url.launch" --es url "https://www.tutorialspoint.com/how-to-update-continues-ui-from-intent-service-in-android"
