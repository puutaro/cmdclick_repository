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
scriptFileName=extract_fannel_logo.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
readonly androidDir="/home/xbabu/Desktop/share/android"
readonly repoPath="${androidDir}/commandclick-repository/fannel"
readonly logoDir="${androidDir}/fannel_logo"
rm "${logoDir}/"*
mkdir -p "${logoDir}"

find /home/xbabu/Desktop/share/android/commandclick-repository/fannel/ \
	-maxdepth 1 -type d  | grep -E "Dir$" | \
awk '{
	logoPath = sprintf("%s/settingImages/logo/logo.png", $0)
	printf "test -f \x22%s\x22 && echo \x22%s\x22\n", logoPath, logoPath
}' | bash | awk \
	-v logoDir="${logoDir}" \
	-v repoPath="${repoPath}" \
'{
	prefix = gensub(repoPath, "", "g", $0)
	prefix = gensub(/^\//, "", "g", prefix)
	# print "prefix "prefix
	prefixListLen = split(prefix, prefixList, "/")
	fannelName = prefixList[1]
	# print "fannelName "fannelName
	printf "cp \x22%s\x22 \x22%s/%s.png\x22\n", $0, logoDir, fannelName
}' | bash