#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="logSwitch:CB=ON!OFF"
setVariableTypes="dispatchYmlName:CB=release.yaml!ci.yaml"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=dispatch_yomel_gh_action.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
logSwitch=OFF
projectRootPath="${HOME}/Desktop/share/shell/os_goods/yomel"
dispatchYmlName=release.yaml
# "/home/xbabu/Desktop/share/android/commandclick-repository/.github/workflows/update_fannel_repository.yml"
# "update_fannel_repository.yml"
# "push_other_fannel_repo_con.yml"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
cd "${projectRootPath}"
readonly dispatchYmlPath="${HOME}/Desktop/share/shell/os_goods/yomel/.github/workflows/${dispatchYmlName}"

echo ${dispatchYmlPath}
readonly root_dir_path=$(\
	echo "${dispatchYmlPath}" \
	| sed 's/\/.github\/workflows\/.*//'\
)
cd "${root_dir_path}"
readonly PARENT_DIR_PATH="$(\
	echo "${dispatchYmlPath}" \
	| sed 's/\/\.github\/workflows.*//' \
)"
readonly dispatchYmlName="$(basename "${dispatchYmlPath}")"


output_log(){
	local runUrl=$(\
		gh run list \
			--workflow="${dispatchYmlName}" \
			--limit 1 \
			--json url\
			| jq -r '.[0].url' \
	)
	brave-browser "${runUrl}"
}

dispatch_gh_action(){
	gh workflow run "${dispatchYmlName}"
	sleep 2
	output_log
}

cd "${PARENT_DIR_PATH}"
case "${logSwitch}" in
	"ON")
		output_log ;;
	*)
		dispatch_gh_action ;;
esac		
