#!/bin/bash

### LABELING_SECTION_START
# 【音声ブラウザ再生ソフト】
# URL1から順に再生
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=amimer_play_list.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
KILL=
SHUFFLE=on
ENDLESS=on
REVERSE=
URL1=https://www.youtube.com/watch?v=fC_J3ZnLBAE
URL2=https://www.youtube.com/watch?v=LD_kTiLq2HU
URL3=https://www.youtube.com/watch?v=LD_kTiLq2HU
URL4=https://www.youtube.com/watch?v=XG5yz10dMDI
URL5=https://www.youtube.com/watch?v=BHPsJpyHVog
URL6=https://www.youtube.com/watch?v=bN1t3-2X3aM
URL7=https://www.youtube.com/watch?v=LPzRT0n9qTM
URL8=https://www.youtube.com/watch?v=7CG2qA_IbAs
URL9=https://www.youtube.com/watch?v=SbxA-K4Ad3c
URL10=https://www.youtube.com/watch?v=kxs9Su_mbpU
URL11=https://www.youtube.com/watch?v=twqQCiBV4zI
URL12=https://www.youtube.com/watch?v=bN1t3-2X3aM
URL13=https://www.youtube.com/watch?v=tLQLa6lM3Us
URL14=https://www.youtube.com/watch?v=b3610XjVdTo
URL15=https://www.youtube.com/watch?v=6TW6bOynrh4
URL16=https://www.youtube.com/watch?v=DWWM7A0IakU
URL17=https://www.youtube.com/watch?v=cn_r8bCzfIE
URL18=https://www.youtube.com/watch?v=NJkQzZOdOsI
URL19=https://www.youtube.com/watch?v=nSjedQsW3B0
URL20=https://www.youtube.com/watch?v=s1I4lusBLHw
URL21=https://www.youtube.com/watch?v=pQ5K2htiw_0
URL22=https://www.youtube.com/watch?v=UxnPjKUdHZE
URL23=
URL24=
URL25=
URL26=
URL27=
URL28=
URL29=
URL30=
URL31=
URL32=
URL33=
URL34=
URL35=
URL36=
URL37=
URL38=
URL39=
URL40=
TARGET_APP="brave"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

export TARGET_APP="${TARGET_APP}"
END_VARIABLE_NUM=10000

execute_current_file_contents(){
	case "${0}" in
		"bash") return
	;; esac
	local LANG="ja_JP.UTF-8"
	local current_dir_path="$(dirname $0)"
	local cmdclick_import_dir_path="$(dirname "${current_dir_path}")/import"

	CURRNET_FILE_SHELL="$(\
		cat \
			<(cat "${cmdclick_import_dir_path}/exec_music_play.sh") \
			<(echo -e "\n") \
			<(cat "${0}" ) \
			<(echo -e "\n") \
			<(echo "play_roop" ) \
			<(echo -e "\n") \
	)"
	local timer_title="music_player"
	x-terminal-emulator -T "${timer_title}" -e bash -c "LANG=\"ja_JP.UTF-8\" ${CURRNET_FILE_SHELL};"
}
execute_current_file_contents
