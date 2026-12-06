#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=detail!simple"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=go_test_for_yomel.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=simple
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
# go install go.uber.org/mock/mockgen@latest \

# pkg="welby-fhir-server/infrastructure/repository"
desc="test: ${pkg}"
make_date(){
	date '+%H:%M:%S'
}
trigger_date=$(make_date)
cd "$HOME/Desktop/share/shell/os_goods/yomel"
aku iro -i "### ${desc} START trigger_date ${trigger_date}"
option=""
case "${mode}" in
	detail) option="-v"
	;;
esac
testCmd="go test \
	./... \
	${option} \
	-timeout=0 | pv "
echo "testCmd: ${testCmd}" | aku iro "color:blue"
bash -c "${testCmd}"
echo "### ${desc} END trigger_date: ${trigger_date}, finish date: $(make_date)" \
| aku iro "color:green"
