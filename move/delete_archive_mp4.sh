#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes="mode:CB=ls!delete"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=delete_archive_mp4.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=delete
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly ARCHIVE_DIR_PATH="/mnt/bigvol/bigshare/娯楽/move/achive"

exec_delete(){
	local disk_space=$(\
		df -B1 /mnt/bigvol \
		| awk 'NR==2 {print $4}'\
	)
	local delete_con=$(\
		find "${ARCHIVE_DIR_PATH}"  \
			-type f \
			-name "*.mp4" \
			-printf "%s\t%p\n" \
	)
	local delete_num=$(\
		echo "${delete_con}" \
		| wc -l \
	)
	echo "${delete_con}" \
	| awk \
		-F $'\t' \
		-v disk_space="${disk_space}" \
		-v delete_num="${delete_num}" \
		' function to_gib(val,   num, unit) {
		        if (val == "" || val == "-") return 0
		        
		        # 文字列から数値部分（整数・少数）のみを抽出
		        match(val, /[0-9.]+/)
		        if (RLENGTH <= 0) return 0
		        num = substr(val, RSTART, RLENGTH) + 0
		        
		        # 数値以降の文字列（単位）を抽出して大文字に変換
		        unit = toupper(substr(val, RSTART + RLENGTH))
		        
		        # 単位に合わせてGiBへ換算 (MiBも0にならず計算されます)
		        if (unit ~ /T/) return num * 1024       # TiB / TB
		        if (unit ~ /M/) return num / 1024       # MiB / MB
		        if (unit ~ /K/) return num / (1024^2)   # KiB / KB
		        return num                              # 指定なし、またはGiB / GB
		    }
		    function basename(path){
		    	path_list_len = split(path, path_list, "/")
		    	return path_list[path_list_len]
		    }

		 BEGIN{
		 	totalGib = 0
		 	gb = 1073741824
		 	count = 0
		 }
		{
			totalGib += to_gib($1)
			line = sprintf ("%.2fGib\t%s\n", $1 / gb, basename($2))
			count++
			if(count % 2 == 0){
				printf ("\033[48;5;194m%s\033[0m\n", line)
				next
			}
			printf ("%s", line)
		}
		END{
			print "--------------------"
			printf ("del_size\tspace\tnum\n")
			printf ("%.2fGib\t%.2fGib->%.2fGib\t%2d\n", totalGib / gb, to_gib(disk_space) / gb, (disk_space + totalGib) / gb, delete_num)
		}' \
		| column -t -s $'\t'
	local delete_cmd=$(\
		echo "${delete_con}" \
		| cut -f 2 \
		| awk '{
			printf ("rm -f \x22%s\x22\n", $0)
		}'\
	)
	echo -n "delete ok? (enter)" \
	| aku iro "color:blue"
	read -e 
	echo "${delete_cmd}" \
	| bash
}

exec_delete
