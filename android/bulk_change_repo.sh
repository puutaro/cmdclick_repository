#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=bulk_change_repo.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 

echo_by_trim(){
	echo "${1}" | awk '{
		gsub(/^[ \t]+/, "", $0)
		gsub(/[ \t]+$/, "", $0)
		if(!$0) next
		if($0 ~ /^#/) next
		print $0
	}'
}

repo_dir_paths="
/home/xbabu/Desktop/share/android/fannels/gCalendarFormatter
/home/xbabu/Desktop/share/android/fannels/saveWebConDialog
/home/xbabu/Desktop/share/android/fannels/fileManager
/home/xbabu/Desktop/share/android/fannels/japanRouteSearcher
/home/xbabu/Desktop/share/android/fannels/webSearcher
/home/xbabu/Desktop/share/android/fannels/ttsPlayer
/home/xbabu/Desktop/share/android/fannels/saveGmailConDialog
/home/xbabu/Desktop/share/android/fannels/ytScraper
/home/xbabu/Desktop/share/android/fannels/fannelStore
/home/xbabu/Desktop/share/android/fannels/image2AsciiArt
/home/xbabu/Desktop/share/android/fannels/urlScraper
/home/xbabu/Desktop/share/android/fannels/txtPdfViewer
/home/xbabu/Desktop/share/android/fannels/ocrViewer
/home/xbabu/Desktop/share/android/fannels/cmdMusicPlayerU
# /home/xbabu/Desktop/share/android/fannels/fannelRepo
/home/xbabu/Desktop/share/android/fannels/savePageUrlDialog
/home/xbabu/Desktop/share/android/fannels/clipFormatMaker
/home/xbabu/Desktop/share/android/fannels/preference
/home/xbabu/Desktop/share/android/fannels/sshTerminal
/home/xbabu/Desktop/share/android/fannels/ctsvViewer
# /home/xbabu/Desktop/share/android/fannels/qrManager
/home/xbabu/Desktop/share/android/fannels/quickStartShell
/home/xbabu/Desktop/share/android/fannels/tapTerminal
/home/xbabu/Desktop/share/android/fannels/selectTyper
/home/xbabu/Desktop/share/android/fannels/saveToGmail
"
repo_dir_paths=$(\
	echo_by_trim "${repo_dir_paths}"\
)

escaper(){
	local con=""
	if [ -p /dev/stdin ]; then
		con="$(cat)"
	else 
		con="${1}"
	fi
	local escape_list="
		.difbk
		.difbk_ignore
		.idea
		.gitignore
		bk
	"
	escape_list="$(echo_by_trim "${escape_list}")"
	escape_list=$(\
		cat \
			<(echo "${escape_list}") \
			<(echo "${escape_list}" | sed 's/$/\//')\
	)
	echo "${escape_list}" | awk -v con="${con}" 'BEGIN {
			printf "echo \x22%s\x22 ", con
		}{
		printf " | grep -vE \x22^%s$\x22", $0
	}' | bash
}

create_commit_cmd(){
	local diff_con="${1}"
	local commit_msg="${2}"

	echo "${diff_con}" \
	| awk -v commit_msg="${commit_msg}" \
	'BEGIN{
		printf "git add "
		}{
		printf "\x22%s\x22 ", $0
	} END {
		print ""
		if(!commit_msg) exit
		printf "git commit -m \x22%s\x22;\n", commit_msg
		printf "git push origin master"
	}'
}


for repo_dir in ${repo_dir_paths}
do
	# echo "${repo_dir}"
	cd "${repo_dir}"
	git checkout -b edit
	continue
	diff_con=$(git status -s | sed 's/^[ \t]*//' | sed 's/ /\t/' | cut -f 2 | awk '{
		gsub(/^[ \t]+/, "", $0)
		gsub(/[ \t]+$/, "", $0)
		if(!$0) next
		print $0
	}' | escaper)
	# escaper "${diff_con}"
	# echo "${diff_con}"
	# continue	
	if [ -z "${diff_con}" ];then
		continue
	fi
	# echo "${diff_con}"
	commit_cmd=$(\
		create_commit_cmd \
			"${diff_con}" \
			"${commit_msg}" \
	)
	echo ""
	echo "## status"
	git status
	echo "## cmd"
	echo "${commit_cmd}" | sed -r 's/(git add)(.*)/\x1b[1;38;5;20m\1 \2\x1b[0m/'
	echo -e "type: commit msg (q: skip): ${repo_dir}"
	read -e  commit_msg
	if [ "${commit_msg}" == "q" ] \
		|| [ -z "${commit_msg}" ];then
		echo "skip"
		continue
	fi
	create_commit_cmd \
			"${diff_con}" \
			"${commit_msg}" \
	| bash
done
