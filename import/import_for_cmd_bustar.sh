#!/bin/bash


readonly CUR_DIR_PATH="$(dirname "$0")"
readonly CMD_STOCK_DIR_PATH="${CUR_DIR_PATH}/cmd_stock"
readonly CMD_STOCK_TSV_PATH="${CMD_STOCK_DIR_PATH}/cmds.tsv"
readonly CMD_STOCK_TSV_BK_PATH="${CMD_STOCK_DIR_PATH}/cmds.tsv.bk"

if [ ! -d "${CMD_STOCK_DIR_PATH}" ]; then
	mkdir -p "${CMD_STOCK_DIR_PATH}"
fi

get_cmd_stock_con(){
	cat "${CMD_STOCK_TSV_PATH}" \
	| awk '{
		gsub(/^[ \t]+/, "", $0)
		gsub(/[ \t]+$/, "", $0)
		if(!$0) next
		print $0
	}'
}


save_cmd_stock_bk(){
	local cmd_stock_con_arg="${1}"
	case "${cmd_stock_con_arg}" in
		"") ;;
		*) echo "${cmd_stock_con_arg}" \
				> "${CMD_STOCK_TSV_BK_PATH}"
			;;
	esac
}

select_cmd_line(){
	local cmd_stock_con_arg="${1}"
	echo "${cmd_stock_con_arg}"\
		| awk -F '\t' '{
			if(!$2){
			 print $1"\t"$1
			 next
			}
			print $0
		}'\
	 	| tac  \
		| sed '/^$/d' \
		| fzf  \
			--delimiter $'\t' \
			--cycle \
			--with-nth 2 \
			--preview 'w3m {1}' \
			--preview-window='wrap:right:60%' \
			--bind 'alt-g:preview-up,alt-G:preview-page-up,alt-b:preview-down,alt-B:preview-page-down' \
			--bind "alt-c:execute(echo {1} | tr -d '\n' | sed -r 's/^(.*)\"(.*)\"(.*)/\2/' | xclip -selection c -i -f)"
			# "$@" 
}



paste_cmd(){
	sleep 1.5
	local before_con=$(echo -n "$(xclip -selection c -o)")
	echo "${1}" | xclip  -selection c 
	wmctrl -a CCerminal || wmctrl -a terminal
	xdotool key Ctrl+Shift+v && xdotool key Return
	echo "${before_con}" | xclip  -selection c 
}

exec_cmd_by_paste(){
	local cmd_arg="${1}"
	paste_cmd "${cmd_arg}"
	# "cd \"${cd_dir}\""
	case "${terminalFocus}" in 
		"OFF") wmctrl -a "Command Click"
	;; esac
}

save_updated_cmd_stock_con(){
	local cmd_stock_con_arg="${1}"
	local selected_cmd_con_arg="${2}"
	local selected_cmd="$(\
		echo "${selected_cmd_con_arg}" \
		| sed 's/\t.*$//g'\
	)"
	case "${selected_cmd}" in
		"") exit 0
	esac
	echo "${cmd_stock_con}"\
	|awk -v selected_cmd_con="${selected_cmd_con_arg}" '
		BEGIN{
			selected_cmd = selected_cmd_con
			gsub(/\t.*/, "", selected_cmd)
			selected_title = selected_cmd_con
			gsub(/.*\t/, "", selected_title)
			if(\
				selected_title ~ /^https:\/\// \
				|| selected_title ~ /^http:\/\// \
			){
				selected_con = selected_cmd
			} else {
				selected_con = selected_cmd"\t"selected_title
			}
			print selected_con
		}
		{
			if($0 == selected_con){
				next
			}
			print $0
	}' \
	| tac \
	| sed '/^$/d' \
		> "${CMD_STOCK_TSV_PATH}"
	exec_cmd_by_paste \
		"${selected_cmd}"\
		>/dev/null 2>&1 &

}

