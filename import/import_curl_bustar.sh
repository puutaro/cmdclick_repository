#!/bin/bash


readonly CUR_DIR_PATH="$(dirname "$0")"
readonly CURL_STOCK_DIR_PATH="${CUR_DIR_PATH}/curl_stock"
readonly CURL_STOCK_TSV_PATH="${CURL_STOCK_DIR_PATH}/curls.tsv"
readonly CURL_STOCK_TSV_BK_PATH="${CURL_STOCK_DIR_PATH}/curls.tsv.bk"

if [ ! -d "${CURL_STOCK_DIR_PATH}" ]; then
	mkdir -p "${CURL_STOCK_DIR_PATH}"
fi

get_curl_stock_con(){
	cat "${CURL_STOCK_TSV_PATH}" \
	| awk '{
		gsub(/^[ \t]+/, "", $0)
		gsub(/[ \t]+$/, "", $0)
		if(!$0) next
		print $0
	}'
}


save_curl_stock_bk(){
	local curl_stock_con_arg="${1}"
	case "${curl_stock_con_arg}" in
		"") ;;
		*) echo "${curl_stock_con_arg}" \
				> "${CURL_STOCK_TSV_BK_PATH}"
			;;
	esac
}

select_curl_line(){
	local curl_stock_con_arg="${1}"
	echo "${curl_stock_con_arg}"\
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



paste_curl(){
	sleep 1.5
	local before_con=$(echo -n "$(xclip -selection c -o)")
	echo "${1}" | xclip  -selection c 
	wmctrl -a CCerminal || wmctrl -a terminal
	xdotool key Ctrl+Shift+v && xdotool key Return
	echo "${before_con}" | xclip  -selection c 
}

exec_curl_by_paste(){
	local curl_arg="${1}"
	paste_curl "${curl_arg}"
	# "cd \"${cd_dir}\""
	case "${terminalFocus}" in 
		"OFF") wmctrl -a "Command Click"
	;; esac
}

save_updated_curl_stock_con(){
	local curl_stock_con_arg="${1}"
	local selected_curl_con_arg="${2}"
	local selected_curl="$(\
		echo "${selected_curl_con_arg}" \
		| sed 's/\t.*$//g'\
	)"
	case "${selected_curl}" in
		"") exit 0
	esac
	echo "${curl_stock_con}"\
	|awk -v selected_curl_con="${selected_curl_con_arg}" '
		BEGIN{
			selected_curl = selected_curl_con
			gsub(/\t.*/, "", selected_curl)
			selected_title = selected_curl_con
			gsub(/.*\t/, "", selected_title)
			if(\
				selected_title ~ /^https:\/\// \
				|| selected_title ~ /^http:\/\// \
			){
				selected_con = selected_curl
			} else {
				selected_con = selected_curl"\t"selected_title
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
		> "${CURL_STOCK_TSV_PATH}"
	exec_curl_by_paste \
		"${selected_curl}"\
		>/dev/null 2>&1 &

}

