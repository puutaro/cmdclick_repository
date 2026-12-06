#!/bin/bash

### Please write bellow with shell script



pulseaudio_start(){
	pulseaudio --kill
	sleep 2
	pulseaudio --start
}


grab_target_tab(){
	local target_tab="${1}"
	local get_cur_fx=$(\
		wmctrl -lx \
		| rga "${TARGET_APP}" \
		| awk '{print $1}'\
	)
	wmctrl -i -a ${get_cur_fx} 
	move_target_title "${target_tab}" \
		&& return 0 \
		|| return 1 
}
export -f grab_target_tab

move_target_title(){
	local target_tab_title="${1}"
	local move_times=0
	local move_limit_times=30
	while :
	do
		case "${target_tab_title}" in 
			"") break ;; esac
		local current_tab_title=$(\
			xdotool getactivewindow getwindowname\
		)
		case "${current_tab_title}" in 
			"${target_tab_title}") return 0;; esac
		xdotool key ctrl+Page_Down
		move_times=$(( move_times + 1 ))
		test "${move_times}" -ge "${move_limit_times}" \
			&& return 1
	done
}

get_used_id(){
	local target_item="used by:" 
	pacmd list-sinks \
	| awk \
		-v target_item="${target_item}" \
		' BEGIN {
			valid_index_count = 0
		}
		{
			if(\
				$0 ~ "\\* index"\
				&& valid_index_count == 0 \
			){
				valid_index_count++
			};
			if(\
				0 < valid_index_count \
				&& valid_index_count < 30\
			){
				valid_index_count++
				if($0 !~ target_item) next
				str_list_len = split($0, str_list, " ");
				print str_list[str_list_len]
				exit
			}
		}'
}

pass_when_zero_volume(){
	local ratency_count=0
	local regular_ratency=$(\
		get_used_id
	)
	while :
	do
	sleep 2
	local current_ratency=$(\
		get_used_id
	)
	test "${current_ratency}" -lt 1 \
		&& ratency_count=$((${ratency_count} + 1))
	test ${ratency_count} -ge 3 \
		&& break
	done
}

browser_list_launchar(){
	local url="${1}"
	local target_app_name="${2}"
	local track_no="${3}"
	brave-browser \
		${url} >/dev/null 2>&1 &
	sleep 2
	wmctrl -a "${target_app_name}"
	local target_tab_title="$(xdotool getactivewindow getwindowname)"
	test -n "${CURRENT_WINDOW_ID}" \
		&& wmctrl -i -a "${CURRENT_WINDOW_ID}"
	sleep 0.1
	local move_window_title=$(\
		xdotool getactivewindow getwindowname \
		| grep -iE "${target_app_name}$" || e=$? \
	)
	echo "[${track_no}] $(date '+%R') ${move_window_title}"
	test "${CURRENT_WINDOW_TITLE}" != "${BEFORE_TARGET_TAB_TITLE}" \
	&& test -n "${move_window_title}" \
	&& move_target_title "${CURRENT_WINDOW_TITLE}"
	pass_when_zero_volume
	CURRENT_WINDOW_ID=$(\
		xdotool getwindowfocus
	)
	CURRENT_WINDOW_TITLE=$(\
		xdotool getactivewindow getwindowname \
	)
	BEFORE_TARGET_TAB_TITLE="${target_tab_title}"
	grab_target_tab "${target_tab_title}" \
	&& xdotool key Ctrl+w \
	|| echo no ctrl+w

}

search_shuffle_end_num(){
	local end_variable_num=100000
	for i in $(seq 1 ${end_variable_num})
	do
		test -z "$(eval 'echo "${URL'${i}'}"')" \
		&& echo $((${i} - 1)) \
		&& return 
	done
}

echo_track_num_by_reverse(){
	local reverse="${1}"
	local fact_vriable_end_num="${2}"
	local first_track_no=1
	test -n "${reverse}" \
	&& echo ${fact_vriable_end_num} \
	&& return
	echo "${first_track_no}"
}

echo_limit_init_track_num_by_reverse(){
	local reverse="${1}"
	local track_no="${2}"
	local play_time="${3}"
	local fact_vriable_end_num=${fact_vriable_end_num}
	test ${play_times} -le ${fact_vriable_end_num} \
		&& echo ${track_no} && return
	echo_track_num_by_reverse \
		"${reverse}" \
		"${fact_vriable_end_num}"
}

echo_limit_init_play_times_by_endless(){
	local play_times="${1}"
	local failure_code=1
	local first_play_times=1
	test ${play_times} -le ${fact_vriable_end_num} \
		&& echo "${play_times}" \
		&& return
	test -z "${ENDLESS}" \
		&& kill ${CURRENT_FILE_PROCESS} \
		&& exit 0
	echo ${first_play_times}
}

echo_culc_track_num_by_reverse(){
	local reverse="${1}"
	local track_no="${2}"
	case "${reverse}" in 
		"") echo $((${track_no} + 1)) ;;
		*) echo $((${track_no} - 1)) ;; esac
}


make_track_no_and_random_list(){
	case "${SHUFFLE}" in
		"") return
		;;
	esac 
	local random_tail_num="${1}"
	while :
	do
		track_no=$(( ${RANDOM} % ${fact_vriable_end_num} + 1 ))
		local grepd_track_no="$(\
			echo "${RANDOM_LIST}" \
			| tr ',' '\n' \
			| grep -E "^${track_no}$"\
		)"
		case "${grepd_track_no}" in
			"") ;;
			*) continue
				;;
		esac
		RANDOM_LIST+=",${track_no}"
		RANDOM_LIST=$(\
			echo "${RANDOM_LIST}" \
			| tr ',' '\n' \
			| tail -n ${random_tail_num} \
			| tr '\n' ','\
			| sed 's/,,*/,/g' \
		)
		break
	done
}



play_roop(){
	RANDOM_LIST=""
	pulseaudio_start
	local fact_vriable_end_num=$(search_shuffle_end_num)
	test ${fact_vriable_end_num} -le 0 \
		&& exit 0
	local random_tail_num=$(echo "scale=0; (${fact_vriable_end_num} * 2 ) / 3 "|bc)
	case "${random_tail_num}" in "0") random_tail_num=1;;esac
	local track_no=$(\
		echo_track_num_by_reverse \
			"${REVERSE}" \
			"${fact_vriable_end_num}" \
		)
	CURRENT_WINDOW_TITLE=""
	BEFORE_TARGET_TAB_TITLE=""
	local play_times=1
	while :
	do
	track_no="${play_times}"
	test -n "${SHUFFLE}" \
		&& make_track_no_and_random_list \
				"${random_tail_num}"
	local url_no="URL${track_no}"
	browser_list_launchar \
		"${!url_no}" \
		"${TARGET_APP}" \
		"${track_no}"
	unset -v url_no
	track_no=$(\
		echo_culc_track_num_by_reverse \
			"${REVERSE}"  \
			"${track_no}"  \
	)
	play_times=$(( ${play_times} + 1 ))
	track_no=$(\
		echo_limit_init_track_num_by_reverse  \
			"${REVERSE}"  \
			"${track_no}"  \
			"${play_times}" \
			"${fact_vriable_end_num}"
	)
	play_times=$(\
		echo_limit_init_play_times_by_endless \
			${play_times} \
	)
	done
}
