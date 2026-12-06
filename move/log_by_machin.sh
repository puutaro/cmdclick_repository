#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=ON
editExecute=ONCE
setVariableTypes="genre:CB=all!end!start!exit!all_finish"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=log_by_machin.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
genre=all
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

case "${1:-}" in
    "") ;;
    *) genre="${1}" ;;
esac

readonly PRESS_LOG_CON=$(\
	cat /mnt/bigvol/bigshare/娯楽/move/achive/press_log.txt)

readonly all_dates=$(\
	echo "${PRESS_LOG_CON}" \
	| awk '{
        current_date = $1
        gsub(/_.*/, "", current_date)
		print current_date
	}' \
	| sort \
	| uniq\
)

exec_log_by_machin(){
	local machin_name="${1}"
	echo "${PRESS_LOG_CON}" \
	| grep -P "\t${machin_name}\t" \
	| awk \
	    -v genre="${genre}"\
	    -v machin_name="${machin_name}" \
	 '
	    # 単位をGiB換算するための関数
	    function to_gib(val,   num, unit) {
	        if (val == "" || val == "-") return 0
	        match(val, /[0-9.]+/)
	        if (RLENGTH <= 0) return 0
	        num = substr(val, RSTART, RLENGTH) + 0
	        unit = toupper(substr(val, RSTART + RLENGTH))
	        
	        if (unit ~ /T/) return num * 1024       # TiB / TB
	        if (unit ~ /M/) return num / 1024       # MiB / MB
	        if (unit ~ /K/) return num / (1024^2)   # KiB / KB
	        return num                              # 指定なし、またはGiB / GB
	    }

	    BEGIN {
	        display_count = 0
	        date_count = 0
	        # 【修正】改行を含む変数は ENVIRON から安全に取得して split する
	        all_date_list_len = split(ENVIRON["all_dates"], all_date_list, "\n")
	    }
	    {
	        grep_genre = sprintf("\t%s\t", toupper(genre))
	        if(genre != "all" && $0 !~ grep_genre) {
	            next
	        }
	        
	        lines[display_count] = $0
	        
	        current_date = $1
	        gsub(/_.*/, "", current_date)
	        machin_label = $3
	        if (current_date != last_date) {
	            last_date = current_date
	            total_input_gib[current_date] = 0
	            total_output_gib[current_date] = 0
	            total_input_num[current_date] = 0
	            date_count++
	            date_list[date_count] = current_date
	        }
	        
	        # 4列目と5列目の容量をGiBに換算して加算 (タブ区切り想定)
	        if($0 ~ /\tEND\t/) {
	            total_input_num[current_date]++
	            total_input_gib[current_date] += to_gib($4)
	            total_output_gib[current_date] += to_gib($5)
	        }
	        
	        display_count++
	    }
	    END {
	        if (display_count <= 0) exit
	        line = machin_name
	        display_count = 0
	        for (j=all_date_list_len; j>=1; j--){
	        	if(display_count >3) break
	            table_date = all_date_list[j]
	            if (table_date == "") continue # 空行対策
	            hit = 0
			    for(i=1; i<=date_count; i++){
			        current_date = date_list[i]
		        	if(current_date != table_date) {
		        		continue
		        	}
		        	hit++
			        line = sprintf("%s\t%.1f(%.1fGib->%.1fGib)[%d]", \
			        	line, \
			        	total_input_gib[current_date] - total_output_gib[current_date],\
			        	total_input_gib[current_date], \
			        	total_output_gib[current_date], \
      		            total_input_num[current_date]\
			        )
			        break
		        }
		        if(!hit){
			        line = sprintf("%s\t%s", line, "-")
		        }
		        display_count++
		    }
	        print line
	    }'
}

# ヘッダーとして日付一覧をタブ区切りで横並びに出力

export -f exec_log_by_machin
export genre
export all_dates

exec_bulk_log_by_machins(){
	echo -en "${all_dates}" \
	| sort -r \
	| head -4 \
	| tr '\n' '\t'  \
	| sed 's/^/-\t/'  \
	| aku iro "back:ccffd9,color:black"
	echo ""

	local machins="$(
		echo "${PRESS_LOG_CON}" \
		| awk '{
			if($3 ~ /^[0-9]/) next
			print $3
		}' \
		| sort \
		| uniq\
	)"
	local times=0
	for m in ${machins}
	do
		local line=$(exec_log_by_machin "${m}")
		if echo "${line}" | grep -qP "\t-\t-\t-\t-";then
			continue
		fi
		if [ $((times % 2)) -eq 0 ]; then
			echo "${line}"
		else
			aku iro "back:ccfaff,color:black"  -i "${line}"
		fi
		times=$((times + 1))
	done
}
exec_bulk_log_by_machins \
| column -t -s $'\t'
