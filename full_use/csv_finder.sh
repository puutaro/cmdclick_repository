#!/bin/bash


### LABELING_SECTION_START
# colmunName: it separated by commas
# :: suffix comma is "fied row mode": lead columns are fixed row and display these and rest all culumns 
# wheres: columName{operator}value separated by commas
# ::operator: ==: grep, != exclude, >: greater than >=:more, =<:less than, <: less, ->:replace value, -->:replace column name 
# when startColumnNum ,startRow is zero, it mean each end col and row num
# when columnRange ,rowRange is zero, it mean each end col and row range num
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ALWAYS
setVariableTypes="rowRange:NUM="
setVariableTypes="inputCsv:MFL="
setVariableTypes="startColumnNum:NUM="
setVariableTypes="columnRange:NUM="
setVariableTypes="startRow:NUM=0!0..100000000!1"
setVariableTypes="displayMethod:CB=cat!less!file"
setVariableTypes="outputFilePath:MDIR="
setVariableTypes="autoQuote:CB=ON!OFF"
setVariableTypes="aggregateDo:CB=ON!OFF!ONLY"
setVariableTypes="autoScroll:CB=no!horizon!rhorizon!vartical!rvartical"
setVariableTypes="scrollBoost:NUM="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd="#ALWAYS while [ ! -e $HOME/csv_finder_ok ] ; do sleep 0.1;   done "
scriptFileName=csv_finder.sh
appIconPath="$HOME/デスクトップ/share/shell/os_goods/data/image/icon/ping/magnifying_glass.png"
### SETTING_SECTION_END


CURRENT_FILE_PATH="${0}"
current_dir_path="$(dirname "${CURRENT_FILE_PATH}")"
import_for_csv_finder_path="$(dirname "${current_dir_path}")/import/import_for_csv_finder.sh"
. "${import_for_csv_finder_path}"
unset -v import_for_csv_finder_path
unset -v current_dir_path


### CMD_VARIABLE_SECTION_START
colmunName=
# p1,a1,sc1,sc3,sc3sq,sc4,sc5,sc6,sc9,sc10,sc11,sc12,sc13,sc33,sc33sq,sc37,sc39,sc56,sc57,sc58,sc115,sc107sq,sc108,sc109,sc116,sc113,sc114,sc117,sc119,sc121sq,bmi2,sc111,sc114a,ssc5,csc4,csc9,p2
wheres=
# 'sc1~女,sc1->男1,a1-->aaa'
startColumnNum=95
startRow=127
scrollBoost=2
columnRange=9
rowRange=9
autoScroll=vartical
displayMethod=cat
inputCsv=/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/exp_fannel/csv/business-financial-data-september-2022-quarter.csv
# /home/xbabu/Desktop/share/shell/os_goods/data/csv/test.csv
# ${HOME}/デスクトップ/share/shell/os_goods/data/csv/airtravel.csv
# /home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/project/cross/media_lead/csv_convert/prod/result/last_csv_out/magic_to_mean_str_2021_Phase1_20221116_1633.csv
outputFilePath=/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/exp_fannel/csv/stock.csv
aggregateDo=OFF
autoQuote=ON
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

separate_bar="====="
stop_temp_file="$HOME/csv_finder_ok"
rm -rf "${stop_temp_file}"
if [ ! -e "${HOME}/デスクトップ" ];then
	inputCsv="${inputCsv/デスクトップ/Desktop}"
fi
backup_current_shell_file


wheres_con=$(\
	echo_wheres_con \
		"${wheres}" \
)
eval "${wheres_con}"



case "${startRow}" in
	""|"0")
		end_row_num=$(cat "${inputCsv}" | wc -l)
		startRow=$(( ${end_row_num} - ${rowRange} ))
;; esac


columnFetchEndNum=$(\
	cat "${inputCsv}" \
		| head -n 1 \
		| awk \
			-F ',' \
			'{print NF}'\
)


case "${startColumnNum}" in
	""|"0")
		startColumnNum=$(( ${columnFetchEndNum} - ${columnRange} ))
;; esac


case "${columnRange}" in
	""|"0")
		columnEndNum=$(( ${columnFetchEndNum} + 1 ))
		;;
	*)
		columnEndNum=$(( ${startColumnNum} + ${columnRange} -1 ))
		;; 
esac


fixdColumnName=" "
set_column_name \
	"${inputCsv}"


case "${rowRange}" in
	""|"0")
		rowRange=$(\
			cat "${inputCsv}" \
				| wc -l \
		)
;;esac


display_method_cat="cat"
display_method_less="less"
display_method_file="file"
case "${displayMethod}" in
	"${display_method_cat}")
		csv_finder_handler \
			"${inputCsv}" \
			"${colmunName}" \
			"${columnEndNum}" \
			"${startColumnNum}" \
			"${startRow}" \
			"${rowRange}" \
			"${autoQuote}" \
			"${fixdColumnName}" \
			"${aggregateDo}"
		make_auto_scroll \
			"${autoScroll}" \
			"${CURRENT_FILE_PATH}"
		touch "${stop_temp_file}"
		exit 0
		;;
	"${display_method_less}")
		csv_finder_handler \
			"${inputCsv}" \
			"${colmunName}" \
			"${columnEndNum}" \
			"${startColumnNum}" \
			"${startRow}" \
			"${rowRange}" \
			"${autoQuote}" \
			"${fixdColumnName}" \
			"${aggregateDo}" \
		| less -XR
		make_auto_scroll \
			"${autoScroll}" \
			"${CURRENT_FILE_PATH}"
		exit 0
		;;
esac

case "${outputFilePath}" in
	"") 
		echo "output file path is not filled"
		exit 0
		;;
	*) ;;
esac
exec_csv_finder \
	"${inputCsv}" \
	"${colmunName}" \
	"${columnEndNum}" \
	"${startColumnNum}" \
	"${startRow}" \
	"${rowRange}" \
	"${autoQuote}" \
	"${fixdColumnName}" \
| sed '/'${separate_bar}'/,$d' \
| sed 's/\t/,/g' \
> "${outputFilePath}"
echo "bellow is csv path"
echo "${outputFilePath}"
