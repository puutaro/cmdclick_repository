#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=ac_format.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
acPath=/home/xbabu/Desktop/share/android/fannels/cmdclickConfig/cmdclickConfigDir/action/changeStateAction.js
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script

set -ue
readonly CMDCLICL_NEWLINE="CMDCLICL_NewsLINE"
readonly CMDCLICL_COMMENT_OUT_NEWLINE="CMDCLICL_CommaenOut_NewsLINE"
readonly CMDCLICK_PREFIX_SPAS="CMDCLICK_PREFIX_SPAS"
readonly CMDCLICK_SEPARATOR="CMDCLICL_SEPRATOR"

separate(){
	local acConArg="${1}"
	echo "${acConArg}" \
	| awk '{
		judge_line = $0
		gsub(/^[ \t]+/, "", judge_line)
		gsub(/[ \t]+$/, "", judge_line)
		if(judge_line ~ /^\/\//){
			print $0
			next
		}
		print judge_line
	}'\
	| awk \
	-v CMDCLICL_NEWLINE="${CMDCLICL_NEWLINE}" \
	-v CMDCLICL_COMMENT_OUT_NEWLINE="${CMDCLICL_COMMENT_OUT_NEWLINE}" \
	-v CMDCLICL_NEWLINE_LEN="${#CMDCLICL_NEWLINE}"\
	-v CMDCLICK_PREFIX_SPAS="${CMDCLICK_PREFIX_SPAS}" \
	-v CMDCLICK_SEPARATOR="${CMDCLICK_SEPARATOR}" \
	-v acCon="${acConArg}"  '
	BEGIN{
		split(acCon, acConList, "\n")
		quote_count=0
		quote_str=""
		escape_char = "/"
		new_line=""
		escape_index = 0
		isQuote = false
	}{
		judge_line = gensub(/^[ \t]+/, "", "g",  $0)
		judge_line = gensub(/[ \t]+$/, "", "g",  judge_line)
		if(!judge_line) {
			next
		}
		if(judge_line ~ /^\/\//){
			gsub(",",CMDCLICK_SEPARATOR, $0)
			print CMDCLICL_COMMENT_OUT_NEWLINE"\n"$0
			next
		}
		before_line = acConList[NR-1]
		char_length = length($0)
		for(i=1;i<=length; i++){
			c = substr($0, i, 1)
			before_c = substr($0, i-1, 1)
			if(before_c == "\x5C") {
				printf c
				continue
			}
			isQuote = c == "\x22" || c == "`"
			if(\
				quote_str == "" \
				&& isQuote \
			){
				quote_str = c
				printf c
				continue
			}
			if(\
				quote_str != "" \
				&& c == "," \
			){
				printf CMDCLICK_SEPARATOR
				continue
			}
			if(\
				quote_str != "" \
				&& isQuote \
			){
				quote_str = ""
				printf c
				continue
			}
			printf c
		} 
	}'
}
exec_ac_format(){
	local acConArg="${1}"
	echo "${acConArg}" \
	| awk '{
		judge_line = $0
		gsub(/^[ \t]+/, "", judge_line)
		gsub(/[ \t]+$/, "", judge_line)
		if(judge_line ~ /^\/\//){
			print $0
			next
		}
		print judge_line
	}'\
	| awk \
	-v CMDCLICL_NEWLINE="${CMDCLICL_NEWLINE}" \
	-v CMDCLICL_NEWLINE_LEN="${#CMDCLICL_NEWLINE}"\
	-v CMDCLICK_PREFIX_SPAS="${CMDCLICK_PREFIX_SPAS}" \
	-v CMDCLICL_COMMENT_OUT_NEWLINE="${CMDCLICL_COMMENT_OUT_NEWLINE}" \
	-v acCon="${acConArg}"  '
	BEGIN{
		split(acCon, acConList, "\n")
		quote_count=0
		quote_str=""
		escape_char = "/"
		new_line=""
		escape_index = 0
		isQuote = false
	}{
		judge_line = gensub(/^[ \t]+/, "", "g",  $0)
		judge_line = gensub(/[ \t]+$/, "", "g",  judge_line)
		if(!judge_line) {
			next
		}
		CMDCLICL_COMMENT_OUT_NEWLINE_PREFIX = "^"CMDCLICL_COMMENT_OUT_NEWLINE
		if(\
			judge_line ~ /^\/\//\
			|| judge_line ~ CMDCLICL_COMMENT_OUT_NEWLINE_PREFIX \
		){
			print "\n"$0
			next
		}
		before_line = acConList[NR-1]
		char_length = length($0)
		for(i=1;i<=length; i++){
			c = substr($0, i, 1)
			before_c = substr($0, i-1, 1)
			if(before_c == "\x5C") {
				printf c
				continue
			}
			isQuote = c == "\x22" || c == "`"
			if(\
				quote_str == "" \
				&& isQuote \
			){
				quote_str = c
				printf c
				continue
			}
			if(\
				quote_str != "" \
				&& c == "|" \
				&& judge_line ~ /^\|/ \
			){
				printf "\n"CMDCLICK_PREFIX_SPAS"\t\t\t|"
				continue
			}
			if(\
				quote_str != "" \
				&& isQuote \
			){
				quote_str = ""
				printf c
				continue
			}
			if(\
				quote_str == "" \
				&& c ~ /[?|&,]/ \
			){
				printf "\n%s", c
				continue
			}
			printf c
		} 
	}'  | awk -v acCon="${acConArg}" \
		-v CMDCLICK_PREFIX_SPAS="${CMDCLICK_PREFIX_SPAS}" \
	 '
		BEGIN {
			split(acCon, acConList, "\n")
		}
		{
			judge_line = gensub(/^[ \t]+/, "", "g",  $0)
			judge_line = gensub(/[ \t]+$/, "", "g",  judge_line)
			if(!judge_line) {
				next
			}
			if(judge_line ~ /^\/\//){
				print "\n"$0
				next
			}
			before_line = gensub(/^[ \t]+/, "", "g" acConList[NR-1])
			before_line = gensub(/[ \t]+$/, "", "g" before_line)
		 	gsub(/^[ \t]+/, "", $0)
		 	gsub(/[ \t]+$/, "", $0)
		 	if(!$0) next
		 	prefix_spas_regex="^"CMDCLICK_PREFIX_SPAS
		 	if($0 !~ prefix_spas_regex	){
 			 	$0 = gensub(/(^[^|?].*)/, "\t\t\\1","g",$0)
 			}
		 	$0 = gensub(/(^[?].*)/, "\t\\1","g",$0)
		 	if(before_line ~ /[ \t]*args=[ \t]*[a-zA-Z]/){
		 		$0 = gensub(/[ \t]*([?]args=)[\t ]*(.*)/, "\t\\1\n\t\t\\2","1",$0)
		 	}
		 	if(before_line ~ /[ \t]*loopArgNames=[ \t]*[a-zA-Z]/){
		 		$0 = gensub(/[ \t]*([?]loopArgNames=)[\t ]*(.*)/, "\t\\1\n\t\t\\2","1",$0)
		 	}
		 	if(before_line ~ /[ \t]*replace=[ \t]*[a-zA-Z]/){
		 		$0 = gensub(/[ \t]*([?]replace=)[\t ]*(.*)/, "\t\\1\n\t\t\\2","1",$0)
		 	}
		 	$0 = gensub(/^([ \t]+\/\/[ \t]+js\/action)/, "\\1","1",$0)
		 	print $0
	 }'\
	  | awk -v CMDCLICK_PREFIX_SPAS="${CMDCLICK_PREFIX_SPAS}" '{
	 	judgeLine = $0
	 	gsub(/^[ \t]+/, "", judgeLine)
	 	gsub(/[ \t]+$/, "", judgeLine)
	 	if(judgeLine == "") next
	 	gsub(CMDCLICK_PREFIX_SPAS, "", $0)
	 	if($0 == "// js/action"){
	 		print $0"\n"
	 		next
	 	}
	 	if($0 == "// js/action/setting"){
	 		print $0"\n\n"
	 		next
	 	}
	 	print $0
	 }'
}

exec_setting_format(){
	local acConArg="$(\
		echo "${1}"| grep -vE "//[ \t]+js/action/setting$"\
	)"
	local acConList=$(separate "${acConArg}")
	set --
	local acConList="${acConList},"
	local last_index=0
	while [ "$acConList" ]; do
	  local field="${acConList%%,*}" # 文字列の最後から見て一番遠いカンマまで削除 = 最初のフィールドを取得
	  acConList="${acConList#*,}" # 文字列の最初から見て一番近いカンマまで削除 = 最初のフィールドを削除
	  set -- "$@" "$field"
	  last_index="$(( last_index + 1 ))"
	done
	local output_con=""
	for i in $(seq "${last_index}")
	do
		local element=$(eval 'echo ${'$i'}')
		local key=$(echo "$element" | sed -r 's/^([a-zA-Z0-9_]+?).*/\1/')
		local value=$(echo "$element" | sed -r 's/^[a-zA-Z0-9_]+?=(.*)/\1/')
		key="$(echo "${key}" | awk \
			-v value="${value}" \
			-v CMDCLICL_COMMENT_OUT_NEWLINE="${CMDCLICL_COMMENT_OUT_NEWLINE}" \
			'{
			if($0 == value){
				print ""
				next
			}
			if(value !~ "="){
				print $0"="value
				next
			}
			if( $0 ==CMDCLICL_COMMENT_OUT_NEWLINE) next
			print $0"="
		}')"
		value=$(echo "$value"\
			| awk '{if($0 ~ "="){print $0}}')
		local format_ac_con=$(\
			exec_ac_format "${value}" \
			| awk -v CMDCLICL_COMMENT_OUT_NEWLINE="${CMDCLICL_COMMENT_OUT_NEWLINE}" \
			'{
				gsub(CMDCLICL_COMMENT_OUT_NEWLINE, "\n", $0)
				print $0
			}'| sed 's/^/\t/g' \
		 ) 
		local concat_format_ac_con=$(\
			cat \
				<(echo -e "\n${key}") \
				<(echo "${format_ac_con}")\
			)
		output_con="${output_con}${concat_format_ac_con},"
	done
	cat \
		<(echo "// js/action/setting") \
		<(\
			echo "${output_con}" \
			| sed 's/'${CMDCLICK_SEPARATOR}'/,/g'\
		) \
	| sed 's/[,]\{1,5\}$/,/g'
}


case "${1:-}" in
	"") ;;
	*) acPath="${1}"
		;;
esac
echo "# format ${acPath}"
acCon=$(cat "${acPath}")
readonly is_jsac_header=$(\
	echo "${acCon}" \
		| head -1 \
		| grep -E "//[ \t]+js/action$"\
)
readonly is_jssetting_header=$(\
	echo "${acCon}" \
		| head -1 \
		| grep -E "//[ \t]+js/action/setting$"\
)
if [ -z "${is_jsac_header}" ] \
	&& [ -z "${is_jssetting_header}" ];then
		echo "Exit, No js action shiban" >&2
		exit 0
fi
case "${is_jssetting_header}" in
	"") ;;
	*) 
		echo "${is_jssetting_header}"
		exec_setting_format "${acCon}"\
		 > "${acPath}"
		exit 0
		;;
esac
case "${is_jsac_header}" in
	"") ;;
	*) 
		echo "${is_jsac_header}"
		exec_ac_format "${acCon}" \
		> "${acPath}"
		exit 0
		;;
esac
