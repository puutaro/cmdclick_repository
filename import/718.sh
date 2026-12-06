#!/bin/bash

### Please write bellow with shell script

export TARGET_APP="${TARGET_APP}"
CURRENT_FILE_PROCESS=$$
CURRENT_FILE_PATH="${0}"
END_VARIABLE_NUM=10000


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

sed_current_file_process=215974
kill_current_process(){
	local sed_current_file_process="${1}"
	ps aux | grep -v grep | grep ${sed_current_file_process} && \
	kill ${sed_current_file_process} \
	|| e=$?
	test -n "${KILL}" && exit 0
}
kill_current_process "${sed_current_file_process}"
unset -v sed_current_file_process

sed_current_file_process(){
	sed -r 's/(^sed_current_file_process)\=.*/\1='${CURRENT_FILE_PROCESS}'/g' \
			-i "${CURRENT_FILE_PATH}"
}
sed_current_file_process

pass_when_zero_volume(){
	local ratency_count=0
	while :
	do
	sleep 2
	local current_ratency=$(\
		pacmd list-sinks \
		| grep -A 15 -E  "\*\sindex" \
		| grep "current latency" \
		| cut -d ':' -f2 \
		| sed -e 's/\s//g' -e 's/ms//g'\
	)
	test "${current_ratency}" == "0.00" \
		&& ratency_count=$((${ratency_count} + 1))
	test ${ratency_count} -ge 3 \
		&& break
	done
}

browser_list_launchar(){
	local url="${1}"
	local target_app_name="brave"
	brave-browser \
		${url} >/dev/null 2>&1 &
	sleep 2
	wmctrl -a "${target_app_name}"
	local target_tab_title="$(xdotool getactivewindow getwindowname)"
	echo "target_tab_title ${target_tab_title}"
	test -n "${CURRENT_WINDOW_ID}" \
		&& wmctrl -i -a "${CURRENT_WINDOW_ID}"
	move_target_title "${CURRENT_WINDOW_TITLE}"
	pass_when_zero_volume
	CURRENT_WINDOW_ID=$(\
		xdotool getwindowfocus
	)
	echo -n "CURRENT_WINDOW_INFO "
	wmctrl -lx | rga "${CURRENT_WINDOW_ID}"
	CURRENT_WINDOW_TITLE=$(\
		xdotool getactivewindow getwindowname \
	)
	grab_target_tab "${target_tab_title}" \
	&& echo ctrl+w && xdotool key Ctrl+w \
	|| echo no ctrl+w
}

search_shuffle_end_num(){
	for i in $(seq 1 ${END_VARIABLE_NUM})
	do
		test -z "$(eval 'echo "${URL'${i}'}"')" \
		&& echo $((${i} - 1)) \
		&& return 
	done
}

echo_track_num_by_reverse(){
	local reverse="${1}"
	local fact_vriable_end_num="${2}"
	test -n "${reverse}" \
	&& echo ${fact_vriable_end_num} \
	&& return
	echo 1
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


fact_vriable_end_num=$(search_shuffle_end_num)
test ${fact_vriable_end_num} -le 0 \
	&& exit 0
track_no=$(\
	echo_track_num_by_reverse \
		"${REVERSE}" \
		"${fact_vriable_end_num}" \
	)
play_times=1
CURRENT_WINDOW_ID=""
CURRENT_WINDOW_TITLE=""
while :
do
test -n "${SHUFFLE}" \
	&& track_no=$((${RANDOM} % ${fact_vriable_end_num} + 1))
echo -n "[${track_no}] "
url_no="URL${track_no}"
browser_list_launchar "${!url_no}"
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
