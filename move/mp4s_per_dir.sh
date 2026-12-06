#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="dirName:CB=ero_move!ero_move2!dorama!anime!variety!f1!movie!tokusatu!variety_split"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=mp4s_per_dir.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
dirName=ero_move2
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly targetDirPath="/mnt/bigvol/bigshare/娯楽/move/${dirName}"
readonly ONE_GB="1073741824"

readonly PRESS_SUFFIX="_pressss.mp4"
agg_total_size(){
	echo "${1}" \
	| awk \
		-F $'\t' \
		-v ONE_GB="${ONE_GB}" \
		'
			function to_num(str){
				return str + 0
			}
			function bytes_to_gib(bytes) {
		        return to_num(bytes) / to_num(ONE_GB)
		    }
		    function basename(path){
		    	path_list_len = split(path, path_list, "/")
		    	return path_list[path_list_len]
		    }

		 BEGIN{
		 	total_byte = 0
		 }
		{
			total_byte += bytes_to_gib($1)
		}
		END{
			printf ("%.2f\n", total_byte)
		}'
	}
readonly total_con=$(\
	find "${targetDirPath}"  \
		-type f \
		-name "*.mp4" \
		-printf "%s\t%p\n" \
)
readonly total_num=$(\
	echo "${total_con}" | wc -l\
)
readonly total_size=$(\
	agg_total_size "${total_con}"\
)
readonly pressed_con=$(\
	find "${targetDirPath}"  \
		-type f \
	    -name "*${PRESS_SUFFIX}" \
		-printf "%s\t%p\n" \
)
readonly pressed_num=$(\
	echo "${pressed_con}" | wc -l\
)
readonly pressed_size=$(\
	agg_total_size "${pressed_con}"\
)
readonly row_num=$(( ${total_num} - ${pressed_num} ))
readonly row_size=$(
	awk \
		-v total_size="${total_size}" \
		-v pressed_size="${pressed_size}" \
	 'BEGIN{
	 	print total_size - pressed_size
	}'
)
aku iro \
	"color:blue,bold" \
	-i "${targetDirPath}"
awk \
	-v total_size="${total_size}" \
	-v pressed_size="${pressed_size}" \
	-v row_size="${row_size}" \
	-v total_num="${total_num}" \
	-v pressed_num="${pressed_num}" \
	-v row_num="${row_num}" \
'BEGIN{
	system(sprintf("aku iro -i \"-\ttotal\trow\tpressed\""))
	printf("num\t%3d\t%3d\t%d\n", total_num, row_num, pressed_num)
	printf("size\t%.2fGib\t%.2fGib\t%.2fGib\n", total_size, row_size, pressed_size)
}' | column -t -s $'\t'
