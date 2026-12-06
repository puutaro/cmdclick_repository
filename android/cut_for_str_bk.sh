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
scriptFileName=cut_for_str_bk.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script
 
readonly src_dir_path="/home/haumi/デスクトップ/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/fannel_bk/str_bk"
readonly src_text_path="${src_dir_path}/src.txt"
# exit 0
# cat "${src_text_path}" \
awk 'BEGIN{
	con = ""
	for(h=0;h<200;h++){
		line = ""
		for(i=0;i<100;i++){
			line = sprintf("%s0", line)
		}
		con = sprintf("%s\n%s", con, line)
	}
	print con
}' | awk '{
 	if($0 ~ /^$/) next
	ext80char = substr(\
		gensub(/[ \t]/, "", "g", $0), 1, 150\
	)
	char_list_length = split(ext80char, char_list, "")
	for(i=1; i<=char_list_length; i++){
		# printf "---"i
		char = char_list[i]
		rnd = int(rand() * i + 1)
		# printf rnd" "
		# # printf ("##%s$$", rnd)
		baseRnd = 1.055^(i - 1)
		rnd_display = int(rand() * i + 1) / 2 
		# 1.045^i
		# printf baseRnd
		if(\
			rnd >= baseRnd\
			|| rnd_display == 1\
		){
			printf("%s", char)
			continue
		}
		printf " "

	}
	printf "\n"
	# print ext80char
	}' | tee "${src_dir_path}/out_text.txt"