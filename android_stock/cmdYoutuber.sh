#!/bin/bash


### LABELING_SECTION_START
# * terminalDo is terminal screen select option
#  - ON: cmdclick terminal (default)
#  - TERMUX: termux terminal,
#  - OFF: no terminal(backend exec)
# * terminalSizeType is cmdclick terminal size option
#  - OFF: no adjust (default)
#  - LONG: LongSize
#  - SHORT: ShortSize
# * terminalOutputMode decide output mode in cmdclick terminal
#  - NORMAL: normal terminal output (default)
#  - REFLASH: Before terminal output, screen resflesh
#  - REFLASH_AND_FIRST_ROW: Before terminal output, screen resflesh and focus first row
#  - DEBUG: stdr + stderr
#  - NO: no output (bacground exec)
# * onAutoExec is ready for start and end script
#  - ON: start or end exec on
#  - OFF: exec off (default)
# * onUpdateLastModify is how updating file last modified status when executing
#  - ON: update this (default)
#  - OFF: no update this
# * historySwitch: switch app history with url history
#  - ON: switch
#  - OFF: no switch
#  - INHERIT: inherit config setting (default)
# * onHistoryUrlTitle is how adding url title to history
#  - ON: add
#  - OFF: no
# * urlHistoryOrButtonExec switch url history or button script exec
#  - INHERIT: inherit config setting
#  - URL_HISTORY: switch url history
#  - BUTTON_EXEC: switch url button script exec
# * onAdBlock: adblock switch
#  - INHERIT: inherit config setting
#  - ON: on
#  - OFF: off
# * onUrlLaunchMacro: url launch macro(when set, cmdclick web terminal don't output)
#  - OFF: no launch
#  - RECENT: recent use url launch
#  - FREQUENCY: most use url launch
# * execJsOrHtmlPath: execute javascript or html file path
#   - disable, when onUrlLaunchMacro is not OFF
# * terminalFontZoom adjust terminal font size (percentage)
# * terminalFontColor adjust terminal font color
# * terminalColor adjust terminal background color
# * setVariableTypes is cmdsection gui edit mini program, reference to github for detail (like gtk yad)
#  - ex) spinner: {cmdVariable}:CB=ON!OFF  
#  - ex) num crementer: {cmdVariable}:NUM=1!1..100!1 (({init})!{min}..{max}!{step})
#  - ex) file selector: {cmdVariable}:FL=
#  - ex) button: {cmdVariable}:BTN=
#    - button execute command 
#      ex) echo $0  
#             ("$0" is current shell path
#      ex) BackStack ls
#             ("BackStack" is backstack, only work when prefix
#      ex) top -n 1 > /dev/null  
#             (when suffix is "> /dev/null" or "> /dev/null 2>&1", no output
#  - ex) dir selector: {cmdVariable}:DIR=
#  - ex) read only: {cmdVariable}:RO=
#  - ex) password: {cmdVariable}:H=
#  - enable multiple specification
#  - ex) 
#  setVariableTypes="{cmdVar1}:CB=ON!OFF"
#  setVariableTypes="{cmdVar2}:FL="
#  setVariableTypes="..."
# * beforeCommand is before shell script execute, run command
# * afterCommand is after shell script execute, run command
# * scriptFileName is your shell file name
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
editExecute=ALWAYS
terminalSizeType=OFF
terminalOutputMode=NORMAL
onUpdateLastModify=ON
historySwitch=ON
urlHistoryOrButtonExec=INHERIT
onAdBlock=INHERIT
execJsOrHtmlPath=
terminalFontZoom=0
terminalColor=
terminalFontColor=
setVariableTypes="tubePlayListName:EFCB=tube"
setVariableTypes="tubePlay:CBB=shuffle!ordinaly|::TermOut::bash '${0}'"
setVariableTypes="STOP:BTN=pkill -9 mpv"
setVariableTypes="numberPlay:NUMB=!1..1000!1|::TermOut::bash '${0}'"
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=cmdYoutuber.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
tubePlayListName=/storage/emulated/0/Documents/cmdclick/AppDir/default/tubePlayList
tubePlay=shuffle
numberPlay=4
STOP=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


set -eu



PARENT_DIR_PATH="$(dirname "$0")"
tubePlayListPath="${PARENT_DIR_PATH}/${tubePlayListName}"
APP_URL_HISTORY_PATH="${PARENT_DIR_PATH}/system/url/cmdclickUrlHistory"
TMP_PLAY_LIST_NAME="tmp_play_list"
TMP_PLAY_LIST_PATH="${PARENT_DIR_PATH}/${TMP_PLAY_LIST_NAME}"
SHUFFLE_MODE="shuffle"
ORDINALY_MODE="ordinaly"
NUMBER_MODE="number"
URL_LAUNCH_ACTION_NAME="com.puutaro.commandclick.url.launch"


package_installer(){
	local package_name="${1}"
	local exist_package=$(\
		pkg list-installed \
			| grep "${package_name}" \
	)
	case "${exist_package}" in
		"") ;;
		*) return ;;
	esac
	pkg install -y "${package_name}"
}


pip_package_installer(){
	local package_name="${1:-}"
	local version="${2:-}"
	local exist_package=$(\
		pip list \
			| grep "${package_name}" \
			| grep "${version}"
	)
	case "${exist_package}" in
		"") ;;
		*) return ;;
	esac
	pip uninstall -y "${package_name}"
	pip install "${package_name}==${version}"
}


termux_mpv_package_installer(){
	local exist_package=$(\
		pip list \
			| grep "Termux-Mpv" \
	)
	case "${exist_package}" in
		"") ;;
		*) return ;;
	esac
	pip install "git+https://github.com/Neo-Oli/Termux-Mpv"
}


play_temp_list(){
	local play_mode="${1:-}"
	termuxmpv \
			--no-video \
			${play_mode}  \
			--loop-playlist=inf \
			--playlist="${TMP_PLAY_LIST_PATH}"
}


number_playing(){
	local number="${1}"
	echo "${number}"
	if [[ ${number} =~ ^[0-9]+(\.[0-9]+)?$ ]] then
		local playUrl=$(\
			cat "${tubePlayListPath}" \
			| sed \
				-n ''${number}'p' \
			| cut -f 2 \
		)
		awk \
			-v playUrl=${playUrl} \
			'BEGIN {
				for(i=0; i < 50; i++){
					print playUrl
				}
			}' > "${TMP_PLAY_LIST_PATH}"
		play_temp_list
		exit 0
	fi
}

launch_html(){
	local title="Cmd Play List"
	local src_path="${APP_URL_HISTORY_PATH}"
	local html_name=$(\
		basename "${tubePlayListPath}" \
			| sed \
				-e 's/ /_/g' \
				-e "s/$/\.html/" \
	)
	local html_path="${PARENT_DIR_PATH}/${html_name}"
	local recnet_two_line="$(\
		head -2 "${src_path}" \
			| cut -f 2 \
			| grep -E "^file://" \
			| sed 's/^file:\/\///' \
	)"
	local recent_url=$(\
			echo "${recnet_two_line}" \
				| sed -n "1p" \
	)

	if [ -f "${html_path}" ] \
		&& [ "${html_path}" == "${recent_url}" ]; then
		return
	fi
	am broadcast \
		-a "com.puutaro.commandclick.html.launch" \
		--es edit_path "${tubePlayListPath}" \
		--es src_path "${src_path}" \
		--es on_click_sort "false" \
		--es filter_code "urlString.startsWith('http') && urlString.includes(\"youtube\");"  \
		> /dev/null 2>&1
}

play_mode_handler(){
	local play_mode="${1}"
	echo "${play_mode}"
	case "${play_mode}" in
		"")
			launch_html
			exit 0
			 ;;
		"${SHUFFLE_MODE}")
			cat "${tubePlayListPath}" \
				| cut -f 2 > "${TMP_PLAY_LIST_PATH}"
			wait
			play_temp_list \
				"--shuffle"
			exit 0
			;;
		"${ORDINALY_MODE}")
			cat "${tubePlayListPath}" \
				| cut -f 2 > "${TMP_PLAY_LIST_PATH}"
			wait
			play_temp_list
			exit 0
			;;
	esac
}


package_installer "mpv"
package_installer "git"
package_installer "termux-api"
package_installer "python"
pip_package_installer "yt-dlp" "2023.2.17"
termux_mpv_package_installer
number_playing "${1:-}"
play_mode_handler "${1:-}"