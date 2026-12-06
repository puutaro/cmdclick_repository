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
scriptFileName=url_show_list.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
KILL=
SHUFFLE=on
ENDLESS=on
REVERSE=
URL1="https://www.youtube.com/watch?v=SiE6euigtSk"
URL2="https://www.youtube.com/watch?v=VYiFoPC3FYU"
URL3="https://www.youtube.com/watch?v=3e_Kfm2dV6s"
URL4="https://www.youtube.com/watch?v=PPwyFlLNhVA"
URL5="https://www.youtube.com/watch?v=lixsgB4TIT4"
URL6=https://www.youtube.com/watch?v=Uby1Bn2D7Ho
URL7=https://www.youtube.com/watch?v=7tGnIdOnB9s
URL8=https://www.youtube.com/watch?v=Kv4oYtyrUb8
URL9=https://www.youtube.com/watch?v=Zr_QlpxVQEg
URL10=https://www.youtube.com/watch?v=exBOn8X_QIA
URL11=https://www.youtube.com/watch?v=WyTRg-DJ99M
URL12=https://www.youtube.com/watch?v=mt1STQodZa4
URL13=https://www.youtube.com/watch?v=croLlqooaEw
URL14=https://www.youtube.com/watch?v=cBTevYXtaZw
URL15=https://www.youtube.com/watch?v=qaCBBwUwHwI
URL16=https://www.youtube.com/watch?v=sONZElivmUk
URL17=https://www.youtube.com/watch?v=G2hlAYsNWs4
URL18=https://www.youtube.com/watch?v=4lkaTGNE5ds
URL19=https://www.youtube.com/watch?v=fawy3htrLI0
URL20=https://www.youtube.com/watch?v=Qnpg9Zc3_iE
URL21=https://www.youtube.com/watch?v=hWYOzCYpM2o
URL22=https://www.youtube.com/watch?v=wL3XPLKE6I0
URL23=https://www.youtube.com/watch?v=jc2LddPIOOM
URL24=https://www.youtube.com/watch?v=z2crdeVgLy8
URL25=https://www.youtube.com/watch?v=8vIux5EO7ck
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
	CURRENT_SHELL_PATH="${0}"
	local LANG="ja_JP.UTF-8"
	local current_dir_path="$(dirname "${0}")"
	local cmdclick_import_dir_path="$(dirname "${current_dir_path}")/import"
	cat "${0}" > "${0}.bk"
	CURRNET_FILE_SHELL="$(\
		cat \
			<(cat "${cmdclick_import_dir_path}/exec_music_play.sh") \
			<(echo -e "\n") \
			<(cat "${0}" ) \
			<(echo -e "\n") \
			<(echo "play_roop" ) \
			<(echo -e "\n") \
	)"
	timer_title="music_player"
	x-terminal-emulator -T "${timer_title}" -e bash -c "LANG=\"ja_JP.UTF-8\" ${CURRNET_FILE_SHELL};"
}
execute_current_file_contents
