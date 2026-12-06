#!/bin/bash

### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminal_size=MAX
terminalFocus=ON
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=firefox_twiter.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL="https://twitter.com/home"
target_tab="Twitter"
target_app="Navigator.firefox"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

#@ Firefoxでツイッタータブを開ける

search_target_tab(){
	roop=1
	while true
	do
		get_cur_tab_title=$(wmctrl -lx | rga "${target_app}"  | awk -F" " '{for(i=4;i<NF;i++) {printf("%s%s",$i,OFS=".")} print $NF}')
		case "${get_cur_tab_title}" in  "${get_first_tab_title}") 
			[ ${roop} -gt 30 ] && break ;; esac
		get_target_tab=$(wmctrl -lx | rga "${target_app}" | rga "${target_tab}" | awk '{print $1}')
		case "${get_target_tab}" in "");; *) exit 0;; esac
		case "${roop}" in 
			"1") get_first_tab_title=$(wmctrl -lx | rga "${target_app}"  | awk -F" " '{for(i=4;i<NF;i++) {printf("%s%s",$i,OFS=".")} print $NF}') ;; esac
		roop=$((${roop} + 1))
		case "${roop}" in "30") break;; esac
		xdotool key Ctrl+Page_Down
		wait
	done
}

get_cur_fx=$(wmctrl -lx | rga "${target_app}" | awk '{print $1}')
case "${get_cur_fx}" in 
	"") 
		firefox &
		sleep 4
		search_target_tab
		firefox "${URL}"
		exit 0
		;;
	*) 
		wmctrl -i -a ${get_cur_fx} 
		search_target_tab
		firefox "${URL}"
		exit 0
		;; esac