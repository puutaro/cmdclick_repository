#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
setVariableTypes="addressSuffix:NUM=!2..100!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=scp_all_fannel.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
fannelDir="/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/fannel"
addressSuffix=3
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
readonly current_dir="$(dirname "${0}")"
cd "${current_dir}"
readonly temp_dir_path="${current_dir}/temp"
readonly exec_scp_shell_path="${temp_dir_path}/exec_scp.sh"
readonly address_prefix="192.168.0"
readonly ssh_address="${address_prefix}.${addressSuffix}"
readonly r_user_name="cmdclick"
readonly remove_server_ad="${r_user_name}@${ssh_address}"
readonly desti_dir="/storage/emulated/0/Documents/cmdclick/AppDir/default"
readonly ssh_port=10022
readonly max_concur=1

function echo_list_con(){
	echo "${1}" \
	| awk \
		-v fannelDir="${fannelDir}" \
		'{
			if(!$0) next; 
			if($0 ~ /^#/) next
			print fannelDir"/"$0
		}' \
	| sort
}
readonly ignore_list_src_con="
cmdclickStartupDir
powerPokerDir
old
exp
"
readonly grep_list_src_con="
qrReader
"
readonly ignore_list_con=$(\
	echo_list_con "${ignore_list_src_con}" \
)
readonly grep_list_con=$(\
	echo_list_con "${grep_list_src_con}" \
)
rm -rf "${temp_dir_path}"
mkdir -p "${temp_dir_path}"

readonly total_paths=$(\
	find \
	"${fannelDir}" \
	-mindepth 1 \
	-maxdepth 1 \
	| sort \
)
readonly total_num=$(echo "${total_paths}" | wc -l)
echo "${total_paths}" \
| awk \
	-v ignore_list_con="${ignore_list_con}" \
	-v grep_list_con="${grep_list_con}" \
	'BEGIN {
		 ignore_list_length = split(ignore_list_con , ignore_list, "\n" )
		 grep_list_length = split(grep_list_con, grep_list, "\n" )
		 print "echo \x22copy.. '${fannelDir}'\x22"
	}
	{
		for(i=1; i<=ignore_list_length; i++){
			current_ignore_line = ignore_list[i]
			if(!current_ignore_line) continue
			if($0 !~ current_ignore_line) continue
			next
			break;
		}
		hit_count = 0
		for(i=1; i<=grep_list_length; i++){
			current_grep_line = grep_list[i]
			if(!current_grep_line) continue
			if($0 !~ current_grep_line) continue
			hit_count++
		}
		if(\
			hit_count == 0 \
			&& grep_list_length != 0 \
		) next
		target_path = $0
		sub("'${fannelDir}'/", "", target_path)
		print "echo -n \x22"NR"/'${total_num}' "target_path"\t\x22 && \x5C"
		print "sshpass -p \x22'${r_user_name}'\x22 \x5C"
		print "\tscp \x5C"
		print "\t-o  \x22StrictHostKeyChecking=no\x22 \x5C" 
		print "\t-o  \x22UserKnownHostsFile=/dev/null\x22 \x5C" 
		print "\t-o  \x22LogLevel QUIET\x22 \x5C" 
		print "\t-P \x22'${ssh_port}'\x22 \x5C"
		print "\t-r \x22"$0"\x22 \x5C"
		print "\t\x22'${remove_server_ad}':'${desti_dir}'\x22/ &"
		# print "sleep 0.3"
		if(NR % 2 == 0) print "wait"
	}
	END {
		print "wait"
		print "echo \x22\x22"
		print "echo \x22copy ok\x22"
		print "exit 0"
	}' \
	> "${exec_scp_shell_path}"
bash "${exec_scp_shell_path}"
