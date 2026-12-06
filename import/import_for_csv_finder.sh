#!/bin/bash



backup_current_shell_file(){
    cat "${current_shell_file}" > "${CURRENT_FILE_PATH}.bk"
}


csv_finder_handler(){
	local inputCsv="${1}"
	local colmunName="${2}"
	local columnEndNum="${3}"
	local startColumnNum="${4}"
	local startRow="${5}"
	local rowRange="${6}"
	local autoQuote="${7}"
	local fixdColumnName="${8}"
	local aggregateDo="${9}"
	case "${aggregateDo}" in
		"ON")
			echo "# ${inputCsv}"
			exec_csv_finder \
				"${inputCsv}" \
				"${colmunName}" \
				"${columnEndNum}" \
				"${startColumnNum}" \
				"${startRow}" \
				"${rowRange}" \
				"${autoQuote}" \
				"${fixdColumnName}" \
			| column -t -s $'\t'
			return
			;;
		"ONLY")
			echo "# ${inputCsv}"
			exec_csv_finder \
				"${inputCsv}" \
				"${colmunName}" \
				"${columnEndNum}" \
				"${startColumnNum}" \
				"${startRow}" \
				"${rowRange}" \
				"${autoQuote}" \
				"${fixdColumnName}" \
			| column -t -s $'\t' \
			| sed '3,/'${separate_bar}'/d'
			return
	;;esac
	echo "# ${inputCsv}"
	exec_csv_finder \
		"${inputCsv}" \
		"${colmunName}" \
		"${columnEndNum}" \
		"${startColumnNum}" \
		"${startRow}" \
		"${rowRange}" \
		"${autoQuote}" \
		"${fixdColumnName}" \
	| column -t -s $'\t' \
	| sed '/'${separate_bar}'/,$d'
}


echo_wheres_con(){
	local wheres="${1}"
	echo "${wheres}" \
	| tr ',' '\n' \
	| sed "s/[^a-zA-Z0-9_<>=!~ -]//g" \
	| sed -r \
		-e 's/^\s*//' \
		-e 's/\s*$//' \
	| sed '/^$/d' \
	| sed \
		-r 's/([a-zA-Z0-9_]*)([<>=!~-]*)(.*)/\1|\2|\3/'\
	| awk '
	BEGIN{
		count=1
	}
	{
		gsub("^ *", "", $0)
		gsub(" *$", "", $0)
		print "where"count"=\x22"$0"\x22"
		count++
	}'
}


format_columns(){
	cat /dev/stdin \
		| awk '{
	 		gsub(/, */, ",", $0)
	 		gsub(/ *,/, ",", $0)
	 		gsub(/,,*/, ",", $0)
	 		print $0
	 	}'
}

set_column_name(){
	local inputCsv="${1}"
	case "${colmunName}" in
		"")
			colmunName=$(\
				cat "${inputCsv}" \
				| head -n 1 \
				| format_columns \
			)
			return
	;;esac
	colmunName=$(\
		echo "${colmunName}" \
		 	| format_columns \
	)
	local fixd_sign=$(\
		echo "${colmunName}" \
		 	| format_columns \
		 	| grep -E ",$"
	)
	case "${fixd_sign}" in
		"") return ;;
	esac
	fixdColumnName=$(\
		echo "${colmunName}" \
		 	| format_columns \
	)
	local curColmunNames=$(\
				cat "${inputCsv}" \
				| head -n 1 \
				| format_columns \
				| tr ',' '\n' \
				| awk \
				-v fixdColumnName="${fixdColumnName}" \
				'{
					if(\
						$0 ~ /^\x22.*\x22$/ \
					) {
						gsub("^\x22", "", $0)
						gsub("\x22$", "", $0)
					} else if(\
						$0 ~ /^\x27.*\x27$/ \
					) {
						gsub("^\x27", "", $0)
						gsub("\x27$", "", $0)
					}
					if(\
						fixdColumnName ~ ","$0","\
						|| fixdColumnName ~ $0","\
						|| fixdColumnName ~ ","$0\
					) next
					print $0
				}' \
				| tr '\n' ',' \
				| sed 's/,$//' \
			)

	colmunName="${fixdColumnName}${curColmunNames}"
}

make_zero_set(){
	local inputCsv="${1}"

	case "${rowRange}" in
		""|"0")
			rowRange=$(\
				cat "${inputCsv}" \
					| wc -l \
			)
	;;esac
	case "${startRow}" in
		""|"0")
			end_row_num=$(cat "${inputCsv}" | wc -l)
			startRow=$(( ${end_row_num} - ${rowRange} ))
			test ${startRow} -lt 0 \
				&& startRow=0 \
				|| e=$?
	;; esac


	local columnFetchEndNum=$(\
		cat "${inputCsv}" \
			| head -n 1 \
			| awk \
				-F ',' \
				'{print NF}'\
		)
	case "${columnRange}" in
		""|"0")
			columnEndNum=$(( ${columnFetchEndNum} + 1 ))
			;;
		*)
			columnEndNum=$(( ${startColumnNum} + ${columnRange} -1 ))
			;; 
	esac
	case "${startColumnNum}" in
		""|"0")
			startColumnNum=$(( ${columnFetchEndNum} - ${columnRange} ))
			test ${startColumnNum} -lt 0 \
				&& startColumnNum=0 \
				|| e=$?
	;; esac
}


make_auto_scroll(){
	local autoScroll="${1}"
	local current_file_path="${2}"
	local vartical="vartical"
	local horizon="horizon"
	local rvartical="rvartical"
	local rhorizon="rhorizon"
	case "${autoScroll}" in
		"${horizon}") 
			local startColumnNum="$(( ${startColumnNum} + ${columnRange} * ${scrollBoost} ))"
			sed -r \
				-e "s/^(startColumnNum=).*/\1${startColumnNum}/" \
				-i "${CURRENT_FILE_PATH}"
			return
			;;
		"${rhorizon}") 
			local startColumnNum="$(( ${startColumnNum} - ${columnRange} * ${scrollBoost} ))"
			test ${startColumnNum} -le 0 && startColumnNum=1 || e=$?
			sed -r \
				-e "s/^(startColumnNum=).*/\1${startColumnNum}/" \
				-i "${CURRENT_FILE_PATH}"
			return
			;;
		"${vartical}")
			local startRow="$(( ${startRow} + ${rowRange} * ${scrollBoost} ))"
			sed -r \
				-e "s/^(startRow=).*/\1${startRow}/" \
				-i "${CURRENT_FILE_PATH}"
			return
			;;
		"${rvartical}")
			local startRow="$(( ${startRow} - ${rowRange} * ${scrollBoost} ))"
			test ${startRow} -le 0 && startRow=1 || e=$?
			sed -r \
				-e "s/^(startRow=).*/\1${startRow}/" \
				-i "${CURRENT_FILE_PATH}"
			return
			;;
	esac
}


exec_csv_finder(){
	local inputCsv="${1}"
	local colmunName="${2}"
	local columnEndNum="${3}"
	local startColumnNum="${4}"
	local startRow="${5}"
	local rowRange="${6}"
	local autoQuote="${7}"
	local fixdColumnName="${8}"
	cat "${inputCsv}" \
	| sed '/^$/d' \
	| awk \
		-F ',' \
		-v colmunName="$(echo "${colmunName}" | sed 's/^,*//')" \
		-v columnEndNum="${columnEndNum}" \
		-v startColumnNum="${startColumnNum}" \
		-v startRow="${startRow}" \
		-v rowRange="${rowRange}" \
		-v separate_bar="${separate_bar}" \
		-v autoQuote="${autoQuote}" \
		-v fixdColumnName="${fixdColumnName}" \
		-v next_str="next" \
		-v where1="${where1}" \
		-v where2="${where2}" \
		-v where3="${where3}" \
		-v where4="${where4}" \
		-v where5="${where5}" \
		-v where6="${where6}" \
		'BEGIN {
			display_count = 0
			column_number = 0
			hit_colmun_count = 0
			column_list_length = split(\
				colmunName, \
				colmunNameList, \
				","\
			) + 1
			fixed_column_count = 0
			hit_fixed_column_order_num_con = ""
			fixed_column_length = split(\
				fixdColumnName, \
				fixdColumnNameList, \
				","\
			)+1
			column_key_list_of[0] = 0
			hit_column_order_num_list[0] = 1
			total_of_every_colmn[0] = 0
			var_total_of_every_colmn[0] = 0
			total_quants_of_every_colmn[0] = 0
			total_unique_of_every_colmn[0] = 0
			total_unique_of_every_colmn_con_of[0] = ""
			split(where1, where_list1, "|")
			split(where2, where_list2, "|")
			split(where3, where_list3, "|")
			split(where4, where_list4, "|")
			split(where5, where_list5, "|")
			split(where6, where_list6, "|")
		}
		function grep_column(\
			colmunName\
		){
			if(NR > 1) return
			gsub(/[\x22 ]/, "", colmunName)
			roop_start_num = fixed_column_count-1
			if(roop_start_num <= 0) roop_start_num = 1
			for( j = roop_start_num; j < columnEndNum+1; j++){
				cur_header_column_name = $j
				gsub(/[\x22 ]/, "", cur_header_column_name)
				if(\
					cur_header_column_name == colmunName \
					|| colmunName == "" \
					|| !colmunName \
				){
					hit_column_order_num_list[hit_colmun_count] = j
					hit_column_name_list[hit_colmun_count] = colmunName
					display_count = 1
					hit_colmun_count++
				}
			}
		}
		function save_quote( \
			temp_culumn_value, \
			autoQuote \
		){
			if(\
				temp_culumn_value ~ /^\x22.*\x22$/ \
				&& autoQuote == "ON" \
			){
				return "\x22"conpared_value"\x22"
			} else if(\
				temp_culumn_value ~ /^\x27.*\x27$/ \
				&& autoQuote == "ON" \
			){
				return "\x27"conpared_value"\x27"
			}
			return conpared_value
		}
		function where_for_header( \
			where_list \
		){
			operator = where_list[2]
			target_column_name = where_list[1]
			gsub(/[\x22 ]/, "", target_column_name)
			conpared_value = where_list[3]
			if(NR > 1) return
			if(target_column_name == "") return
			if(operator == "") return
			if(conpared_value == "") return
			for(i = 0; i<hit_colmun_count;i++){
				current_focus_header_column = hit_column_name_list[i]
				gsub(/[\x22 ]/, "", current_focus_header_column)
				if(\
					operator == "-->" \
					&& current_focus_header_column == target_column_name \
				) {
					$hit_column_order_num_list[i] = save_quote( \
							$hit_column_order_num_list[i], \
							autoQuote \
					)
				}
			}
		}
		function where( \
			where_list \
		){
			operator = where_list[2]
			target_column_name = where_list[1]
			gsub(/[\x22 ]/, "", target_column_name)
			conpared_value = where_list[3]
			conpared_num_value = conpared_value
			gsub(/[^0-9]/, "", conpared_num_value)
			if(NR == 1) return
			if(target_column_name == "") return
			if(operator == "") return
			if(conpared_value == "") return
			for(i = 0; i < hit_colmun_count+1; i++){
				cur_hit_column_name = hit_column_name_list[i]
				cur_hit_column_value = $hit_column_order_num_list[i]
				if(!cur_hit_column_value) continue
				gsub(/[^a-zA-Z0-9_<>=!~-]/, "", cur_hit_column_value)
				cur_hit_num_column = cur_hit_column_value
				gsub(/[^0-9]/, "", cur_hit_num_column)
				if(\
					operator == "==" \
					&& cur_hit_column_name == target_column_name \
					&& cur_hit_column_value != conpared_value \
				) return next_str
				if(\
					operator == "!=" \
					&& cur_hit_column_name == target_column_name \
					&& cur_hit_column_value == conpared_value \
				) return next_str
				if(\
					operator == "<" \
					&& cur_hit_column_name == target_column_name \
					&& cur_hit_num_column >= conpared_num_value \
				) {
					return next_str
				}
				if(\
					operator == "<=" \
					&& cur_hit_column_name == target_column_name \
					&& cur_hit_num_column > conpared_num_value \
				) return next_str
				if(\
					operator == ">" \
					&& cur_hit_column_name == target_column_name \
					&& cur_hit_num_column <= conpared_num_value \
				) return next_str
				if(\
					operator == ">=" \
					&& cur_hit_column_name == target_column_name \
					&& cur_hit_num_column < conpared_num_value \
				) return next_str
				if(\
					operator == "~" \
					&& cur_hit_column_name == target_column_name \
					&& cur_hit_column_value !~ conpared_value \
				) return next_str
				if(\
					operator == "!~" \
					&& cur_hit_column_name == target_column_name \
					&& cur_hit_column_value ~ conpared_value \
				) return next_str
				if(\
					operator == "->" \
					&& cur_hit_column_name == target_column_name \
				) {
					$hit_column_order_num_list[i] = save_quote( \
							$hit_column_order_num_list[i], \
							autoQuote \
					)
				}
			}
		}
		function grep_fixed_column(\
			colmunName \
		){
			if(NR > 1) return
			gsub(/[\x22 ]/, "", colmunName)
			for(j = 1; j < fixed_column_length+1; j++){
				cur_fixed_column_name = $j
				if(cur_fixed_column_name == "") continue
				gsub(/[\x22 ]/, "", cur_fixed_column_name)
				if(\
					cur_fixed_column_name == colmunName \
				){
					hit_fixed_column_order_num_con = hit_fixed_column_order_num_con"\n"colmunName"\n"
					fixed_column_count++
				}
			}
		}
		function unique_count(\
			cur_column_order_num, \
			cur_hit_column_value \
		){
			if(NR == 1) return
			cur_unique_con = total_unique_of_every_colmn_con_of[cur_column_order_num]
			how_lit_unique = index(\
				cur_unique_con,\
				"\n"cur_hit_column_value"\n" \
			)
			if(how_lit_unique != 0) return
			total_unique_of_every_colmn_con_of[cur_column_order_num] = cur_unique_con"\n"cur_hit_column_value"\n"
			total_unique_of_every_colmn[cur_column_order_num]++
		}
		function display_row_order_num(\
			hit_colmun_count, \
			hit_column_order_num_list \
		){
			if(NR > 1) return
			printf "-\t"
			for(i = 0; i<hit_colmun_count;i++){
				printf hit_column_order_num_list[i]"\t"
				if(i == hit_colmun_count-1) printf "\n"
			}
		}
		{ 
			if(display_count == 0) {
				for (i = 1; i < fixed_column_length; i++){
					grep_fixed_column(\
						fixdColumnNameList[i]\
					)
				}
				for (i = 1; i < column_list_length; i++){
					if(\
						fixed_column_count < i \
						&& i < startColumnNum \
					) {
						continue
					}
					grep_column(\
						colmunNameList[i]\
					)
				}
			}
			if(\
				display_count <= 0 \
				|| hit_colmun_count == 0\
			) next
			if(\
				NR > 1 \
				&& NR < startRow \
			) next
			if(display_count > rowRange) exit
			where_for_header(where_list1)
			where_for_header(where_list2)
			where_for_header(where_list3)
			where_for_header(where_list4)
			where_for_header(where_list5)
			where_for_header(where_list6)
			where_for_header(where_list7)
			where_for_header(where_list8)
			where_for_header(where_list9)
			where_for_header(where_list10)
			return_next = ""
			return_next = where(where_list1)
			if(return_next == next_str) next
			return_next = ""
			return_next = where(where_list2)
			if(return_next == next_str) next
			return_next = ""
			return_next = where(where_list3)
			if(return_next == next_str) next
			return_next = ""
			return_next = where(where_list4)
			if(return_next == next_str) next
			return_next = ""
			return_next = where(where_list5)
			if(return_next == next_str) next
			return_next = ""
			return_next = where(where_list6)
			if(return_next == next_str) next
			return_next = ""
			return_next = where(where_list7)
			if(return_next == next_str) next
			return_next = ""
			return_next = where(where_list8)
			if(return_next == next_str) next
			return_next = ""
			return_next = where(where_list9)
			if(return_next == next_str) next
			return_next = ""
			return_next = where(where_list10)
			if(return_next == next_str) next
			display_row_order_num(\
				hit_colmun_count, \
				hit_column_order_num_list \
			)
			printf NR"|\t"
			for(i = 0; i<hit_colmun_count;i++){
				cur_clumn_number = hit_column_order_num_list[i]
				cur_hit_column_value = $cur_clumn_number
				gsub("^ *", "", cur_hit_column_value)
				gsub(" *$", "", cur_hit_column_value)
				if(i < fixed_column_count){
					printf "*"cur_hit_column_value"\t"
					unique_count(\
						i, \
						cur_hit_column_value \
					)
				} else {
					printf cur_hit_column_value"\t"
					unique_count(\
						i, \
						cur_hit_column_value \
					)
				}
				total_of_every_colmn[cur_clumn_number] += cur_hit_column_value
				var_total_of_every_colmn[cur_clumn_number] = cur_hit_column_value * cur_hit_column_value
				total_quants_of_every_colmn[cur_clumn_number]++
				column_key_list_of[cur_hit_column_value] = hit_column_order_num_list[i]
			}
			printf "\n"
			display_count++
		}
		function display_total(\
			hit_colmun_count, \
			hit_column_order_num_list ,\
			total_of_every_colmn \
		){
			printf "-\t"
			for(i = 0; i<hit_colmun_count;i++){
				cur_clumn_number = hit_column_order_num_list[i]
				printf "t("total_of_every_colmn[cur_clumn_number]"\t"
			}
			print "\n"
		}
		function display_unique(\
			hit_colmun_count, \
			hit_column_order_num_list ,\
			total_unique_of_every_colmn \
		){
			printf "-\t"
			for(i = 0; i<hit_colmun_count;i++){
				cur_clumn_number = hit_column_order_num_list[i]
				printf "u("total_unique_of_every_colmn[i]"\t"
			}
			print "\n"
		}

		function display_quants(\
			hit_colmun_count, \
			hit_column_order_num_list ,\
			total_quants_of_every_colmn \
		){
			printf "-\t"
			for(i = 0; i<hit_colmun_count;i++){
				cur_clumn_number = hit_column_order_num_list[i]
				printf "q("total_quants_of_every_colmn[cur_clumn_number]-1"\t"
			}
			print "\n"
		}
		function display_mean(\
			hit_colmun_count, \
			hit_column_order_num_list ,\
			total_of_every_colmn ,
			total_quants_of_every_colmn \
		){
			printf "-\t"
			for(i = 0; i<hit_colmun_count;i++){
				cur_clumn_number = hit_column_order_num_list[i]
				column_quants = total_quants_of_every_colmn[cur_clumn_number] -1
				if(column_quants == 0){
					printf "0\t"
					continue
				}
				printf "m("int(total_of_every_colmn[cur_clumn_number]/column_quants)"\t"
			}
			print "\n"
		}
		END {
			print separate_bar
			display_total(\
				hit_colmun_count, \
				hit_column_order_num_list ,\
				total_of_every_colmn \
			)
			display_unique(\
				hit_colmun_count, \
				hit_column_order_num_list ,\
				total_unique_of_every_colmn \
			)
			display_quants(\
				hit_colmun_count, \
				hit_column_order_num_list ,\
				total_quants_of_every_colmn \
			)
			display_mean(\
				hit_colmun_count, \
				hit_column_order_num_list ,\
				total_of_every_colmn ,
				total_quants_of_every_colmn \
			)
		}'
}
