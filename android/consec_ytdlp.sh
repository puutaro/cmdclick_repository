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
scriptFileName=consec_ytdlp.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 

readonly concurrency=5
readonly ytdlp_cmd="$(echo 'bash 
	"/support/extract_audio_streaming_map.sh" 
	"https://www.youtube.com/watch?v=bXQJ8lxXQ3U&pp=ygUh44Ga44Gj44Go55yf5aSc5Lit44Gn44GE44GE44Gu44Gr"' \
| tr -d '\n' | awk -v concurrency="${concurrency}" '{
	for(i = 0; i < concurrency; i++){
		printf "time echo \x27%s\x27 | curl -XPOST -d @- -s 192.168.0.3:3333 & \n", $0
	}
}END {
	print "wait"
}')"
# echo "${ytdlp_cmd}"
# exit 0
for i in $(seq 20)
do
echo "### ${i}"
free
bash -c "${ytdlp_cmd}"
# time echo "${ytdlp_cmd}" | curl -XPOST -d @- -s 192.168.0.3:3333 &
# time echo "${ytdlp_cmd}" | curl -XPOST -d @- -s 192.168.0.3:3333 &
# time echo "${ytdlp_cmd}" | curl -XPOST -d @- -s 192.168.0.3:3333 &
# time echo "${ytdlp_cmd}" | curl -XPOST -d @- -s 192.168.0.3:3333 &
# time echo "${ytdlp_cmd}" | curl -XPOST -d @- -s 192.168.0.3:3333 &
wait
done