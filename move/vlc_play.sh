#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=ON
editExecute=OFF
setVariableTypes="onLoop:CB=ON!OFF"
setVariableTypes="mode:CB=history!search!play!paste"
setVariableTypes="onThumbnail:CB=ON!OFF"
setVariableTypes="onDebug:CB=ON!OFF"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=vlc_play.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=search
playMp4Name=LIFE-IS-MONEY～世の中お金で見てみよう～_1_55t3223_01sp1t_today_511900_20260710003053_20260710_003053_pressss.mp4
moveDirPrefix=/mnt/bigvol/bigshare/娯楽/move
onThumbnail=OFF
onLoop=ON
onDebug=OFF
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


set -ue

e=""
vlc_file_path="$(readlink -f /usr/local/bin/v)"
if [ ! -f "${vlc_file_path}"  ];then
	vlc_file_path="${0}"
fi
readonly VLC_FILE_PATH="${vlc_file_path}"
readonly VLC_PLAY_DIR_PATH="$(dirname "${VLC_FILE_PATH}")/vlc_playDir"
readonly VLC_PLAY_HISTORY_PATH="${VLC_PLAY_DIR_PATH}/history.txt"

exec_vlc_play(){
	local playMp4PathArg="${1}"
	local play_cmd="mpv"
	if [ ! -f "${playMp4PathArg}" ];then
		echo "playMp4Path not exit: ${playMp4PathArg}"
		exit 1
	fi

	local option=""
	case "${onLoop}" in
		ON)
			option="--loop-file=yes"
			;;
		*) ;;
	esac
	local debugRedirect=" "
	if [ -f "${playMp4PathArg}" ];then
		touch "${playMp4PathArg}"
	fi
	# pkill -x mpv 2>/dev/null
	pkill -x mpv 2>/dev/null || true
	sleep 0.2
	case "${onThumbnail}" in
		OFF)
			option="${option} --script-opts=mpv_thumbnail_script-autogenerate=no"
			;;
		*)
			;;
	esac
	case "${onDebug}" in
		OFF)
			${play_cmd} \
				${option} \
				"${playMp4PathArg}" \
				>/dev/null 2>&1 &
			;;
		*)
			${play_cmd} \
				${option} \
				"${playMp4PathArg}" &
			;;
	esac
	local save_play_history_con=$(\
		cat \
			<(cat "${VLC_PLAY_HISTORY_PATH}") \
			<(echo -e "$(date '+%Y-%m-%d_%H:%M')\t${playMp4PathArg}") \
		| sed '/^$/d' \
		| tac \
		| uniq -f 1 \
		| tac \
		| tail -100  \
	)
	sleep 0.5
	echo "${save_play_history_con}" \
		> "${VLC_PLAY_HISTORY_PATH}"
}
get_mp4_path_from_history(){
	local vlc_play_history_con=$(\
		cat "${VLC_PLAY_HISTORY_PATH}")
	case "${vlc_play_history_con}" in
		"")
			echo "vlc_play_history_con is blank: ${vlc_play_history_con}"
			exit 1
			;;
	esac
	local vlc_play_history_file_name_con=$(\
		echo "${vlc_play_history_con}" \
		| awk -F'\t' '{
	    n = split($2, path, "/");
	    file_name=path[n]
	    file_prefix=path[n-3]"|"path[n-2]
	    print $1 "\t" file_prefix"|"file_name "\t" $2"\t"file_prefix
	}')
	echo "${vlc_play_history_file_name_con}"\
		| tac \
		| fzf \
			--cycle \
			 --exact \
			--no-sort \
			--preview 'echo {} | cut -f 4; echo {} | cut -f 2 | sed "s/\.mp4//"  | cut -d"|" -f 3 | sed -E "s/[0-9]{4}.*//"; echo "";echo {} | cut -f 2 | sed "s/\.mp4//" | cut -d"|" -f 3 | curl -s "https://www.themoviedb.org/search/movie?language=ja-JP&query=$(cat | sed -E "s/_.*//" |  jq -sRr @uri)"  | grep -oP "(?<=<p>).*?(?=</p>)" | head -1 | fold -w 40; echo "";echo {}| cut -f 3 | mediainfo "$(cat)"' \
			--bind 'alt-b:execute(echo {} | cut -f 2 | sed "s/\.mp4//" | cut -d"|" -f 3 | brave-browser "https://www.google.com/search?q=$(cat | sed -E "s/_.*//" | sed "s/$/ どんな内容？/" |  jq -sRr @uri)")' \
		| awk -F'\t' '{print $3}'
}
focus_termial(){
	local SEARCH_WINDOW="xfce4-terminal.Xfce4-terminal"

	local ACTIVATE_ACTIVE_WINDOW_ID=$(wmctrl -xl | grep "${SEARCH_WINDOW}" | tail -n -1 | awk '{print $1}')
	case "${ACTIVATE_ACTIVE_WINDOW_ID}" in 
		"") 
			xfce4-terminal --title "${SEARCH_WINDOW}" --maximize &
			exit 0
			;;
		*) 
			wmctrl -i -a ${ACTIVATE_ACTIVE_WINDOW_ID} 
			;; esac
}
PLAY_MP4_NAME_ENTRY=""
MODE_ENTRY=""
read_args(){
	local STR=""
	while (( $# > 0 ))
	do
	case "${1}" in
		--mode)
			MODE_ENTRY="${2}"
			shift
			;;
		-*)
			echo "no option: ${1}"
			exit 1
			;;
		*)	
			PLAY_MP4_NAME_ENTRY+="${1:-}"
			;;
	esac
	shift
	done
}
read_args "${@}"

case "${MODE_ENTRY}" in
	"");;
	*)
		mode="${MODE_ENTRY}"
		;;
		*)
		;;
esac

echo "mode: ${mode}"
case "${mode}" in
	"history")
		playMp4Path=$(\
			get_mp4_path_from_history)
		test -z "${playMp4Path}" \
		&& exit 0
		;;
	"search")
		playMp4Name=$(\
			find "${moveDirPrefix}"\
				-type f \
				-name '*.mp4'\
				-printf '%T@ %p\n' \
			| sort -n -r \
			| cut -d' ' -f2- \
			| awk '{
			    n = split($0, path, "/");
			    file_name=path[n]
			    file_prefix=path[n-3]"|"path[n-2]
			    print file_prefix "|" file_name "\t"$0"\t"file_prefix
			}' \
			| fzf \
				--cycle \
				 --exact \
				--no-sort \
				--preview 'echo {} | cut -f 3 ;echo {} | cut -f 1  | cut -d"|" -f 3 | sed "s/\.mp4//" | sed -E "s/[0-9]{4}.*//"; echo "";echo {} | cut -f 1 | sed "s/\.mp4//" | cut -d"|" -f 3 | curl -s "https://www.themoviedb.org/search/movie?language=ja-JP&query=$(cat | sed -E "s/_.*//" |  jq -sRr @uri)"  | grep -oP "(?<=<p>).*?(?=</p>)" | head -1 | fold -w 40; echo ""; echo {}  | cut -f 2 | mediainfo "$(cat)"' \
			--bind 'alt-b:execute(echo {} | cut -f 1 | sed "s/\.mp4//" | cut -d"|" -f 3 | brave-browser "https://www.google.com/search?q=$(cat | sed -E "s/_.*//" | sed "s/$/ どんな内容？/" |  jq -sRr @uri)")' \
			| cut -f 1\
			| awk '{
			    n = split($1, path, "|");
			    file_name=path[n]
			    gsub(/\.mp4$/, "", file_name)
			    print file_name
			}'\
		)
		test -z "${playMp4Name}" \
		&& exit 0
		echo playMp4Name ${playMp4Name}
		playMp4Path=$(\
			find "${moveDirPrefix}" \
			    -type f \
			    -name "*.mp4" \
			    -path "*${playMp4Name//\\/\\\\}*" \
			    -print \
		)
		echo ${playMp4Path}
		test $(echo "${playMp4Path}" | wc -l) -ge 2 \
			&& echo -e "playMp4Path is multiple:\n\n${playMp4Path}" \
				| aku iro "color:red" \
			&& exit 1
		sleep 0.5
		;;
	paste)
		playMp4Name="$(basename "${PLAY_MP4_NAME_ENTRY}")"
		test -z "${playMp4Name}" && exit 1 || echo ""
		cat "${VLC_FILE_PATH}" > "${VLC_PLAY_DIR_PATH}/$(basename $0).bk"
		sed \
			-e "s|^playMp4Name=.*|playMp4Name=${playMp4Name}|" \
			-i "${VLC_FILE_PATH}"
		sleep 0.5
		focus_termial
		sleep 0.2
		readonly romaji_on=2
		if [ "$(fcitx5-remote)" -eq "${romaji_on}" ];then
			xdotool key Zenkaku_Hankaku || e=$?
			sleep 0.1
		fi
		# xdotool type "bash ${0} --mode play"
		xdotool type "v --mode play"
		xdotool key  Return
		exit 1

		;;
	*)
		aku iro -i "playMp4Name: ${playMp4Name}"
		playMp4Path=$(\
			find "${moveDirPrefix}" \
			    -type f \
			    -name "*.mp4" \
			    -path "*${playMp4Name//\\/\\\\}*" \
			    -print \
		)
		test $(echo "${playMp4Path}" | wc -l) -ge 2 \
			&& echo -e "playMp4Path is multiple:\n\n${playMp4Path}" \
				| aku iro "color:red" \
			&& exit 1
		sleep 0.5
		;;
esac
aku iro "color:blue" -i "playMp4Path: ${playMp4Path}"
exec_vlc_play \
	"${playMp4Path}" \
	"${onLoop}"
