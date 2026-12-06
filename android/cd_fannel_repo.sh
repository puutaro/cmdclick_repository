#!/bin/bash

### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="fannelName:CB=clipFormatMaker!cmdGpt35!cmdMusicPlayerU!ctsvViewer!fannelStore!fileManager!gCalendarFormatter!image2AsciiArt!japanRouteSearcher!ocrViewer!preference!qrCreator!qrManager!quickStartShell!saveGmailConDialog!savePageUrlDialog!saveWebConDialog!selectMenu!selectTyper!saveToGmail!sshTerminal!tapTerminal!textToSpeech!textToSpeech2!ttsPlayer!txtPdfViewer!urlScraper!webSearcher!ytScraper"
beforeCommand=
afterCommand=
scriptFileName=cd_fannel_repo.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
fannelName=textToSpeech
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script

cd_dir="${HOME}/Desktop/share/android/fannels/${fannelName}"

# sleep 1.5
paste_cmd(){
	local before_con=$(echo -n "$(xclip -selection c -o)")
	echo "${1}" | xclip  -selection c 
	wmctrl -a CCerminal || wmctrl -a terminal
	xdotool key Ctrl+Shift+v && xdotool key Return
	echo "${before_con}" | xclip  -selection c 
}

paste_cmd "cd \"${cd_dir}\""
case "${terminalFocus}" in "OFF") wmctrl -a "Command Click";; esac
