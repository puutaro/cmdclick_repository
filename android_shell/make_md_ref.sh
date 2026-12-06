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
scriptFileName=make_md_ref.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
argPath=/home/xbabu/Desktop/share/android/CommandClick/md/developer/configs/settingImport.md
# /home/xbabu/Desktop/share/android/CommandClick/md/developer/configs/listIndexConfig.md
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly full_path_contain_str="/CommandClick/"
readonly prefix="github.com/puutaro/CommandClick/blob/master" 
readonly relativePath=$(echo "${argPath}" \
	| awk -v full_path_contain_str="${full_path_contain_str}" '{
		if($0 !~ full_path_contain_str){
			print $0
			next	
		}
		cut_regex = ".*"full_path_contain_str
		gsub(cut_regex, "", $0)
		print $0
	}' | sed 's/\/\//\//g'\
)
readonly baseUrl="${prefix}/${relativePath}"
echo "https://${baseUrl//\/\//\/}" \
| xclip -selection c
readonly con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo -n "${con}"  | xclip -selection c
