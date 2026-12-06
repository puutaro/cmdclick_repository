#!/bin/bash


readonly CUR_DIR_PATH="$(dirname "$0")"
readonly URL_STOCK_DIR_PATH="${CUR_DIR_PATH}/url_stock"
export URL_STOCK_TSV_PATH="${URL_STOCK_DIR_PATH}/urls${TSV_SUFFIX}.tsv"
readonly URL_STOCK_TSV_BK_PATH="${URL_STOCK_DIR_PATH}/urls${TSV_SUFFIX}.tsv.bk"

if [ ! -d "${URL_STOCK_DIR_PATH}" ]; then
	mkdir -p "${URL_STOCK_DIR_PATH}"
fi

get_url_stock_con(){
	cat "${URL_STOCK_TSV_PATH}" \
	| awk '{
		gsub(/^[ \t]+/, "", $0)
		gsub(/[ \t]+$/, "", $0)
		if(!$0) next
		print $0
	}'
}

edit_url_tsv(){
	subl "${URL_STOCK_TSV_PATH}"
	subl "${goPath}"
	sleep 1 && wmctrl -i -a "$(\
		wmctrl -lx \
		| awk '(\
			$0 ~ / sublime_text.Sublime_text / \
			|| $0 ~ / [sS]ubl.[sS]ubl /\
		){print $1}')" &
}
export -f edit_url_tsv


save_url_stock_bk(){
	local url_stock_con_arg="${1}"
	case "${url_stock_con_arg}" in
		"") ;;
		*) echo "${url_stock_con_arg}" \
				> "${URL_STOCK_TSV_BK_PATH}"
			;;
	esac
}

select_url_line(){
	local url_stock_con_arg="${1}"
	echo "${url_stock_con_arg}"\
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
			--bind "alt-c:execute(echo {1} | tr -d '\n' | sed -r 's/^(.*)\"(.*)\"(.*)/\2/' | xclip -selection c -i -f)" \
			--bind "alt-e:execute(edit_url_tsv)"
			# "$@" 
}

save_updated_url_stock_con(){
	local url_stock_con_arg="${1}"
	local selected_url_con_arg="${2}"
	local selected_url="$(\
		echo "${selected_url_con_arg}" \
		| sed 's/\t.*$//g'\
	)"
	case "${selected_url}" in
		"") exit 0
	esac
	echo "${url_stock_con}"\
	|awk -v selected_url_con="${selected_url_con_arg}" '
		BEGIN{
			selected_url = selected_url_con
			gsub(/\t.*/, "", selected_url)
			selected_title = selected_url_con
			gsub(/.*\t/, "", selected_title)
			if(\
				selected_title ~ /^https:\/\// \
				|| selected_title ~ /^http:\/\// \
			){
				selected_con = selected_url
			} else {
				selected_con = selected_url"\t"selected_title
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
		> "${URL_STOCK_TSV_PATH}"
	/usr/bin/google-chrome-stable \
		"${selected_url}"\
		>/dev/null 2>&1 &

}

