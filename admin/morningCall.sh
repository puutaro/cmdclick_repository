#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminalFocus=ON
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=morningCall.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
. "$HOME/Desktop/share/shell/cmdclick/import/echo_greeding_base.sh"

morningCall(){
echo "おはようございます。
在宅勤務を開始します。

■作業時間
$(get_current_time) - $(date '+%H:%M' -d "4 hour")

■作業内容
・

よろしくお願いいたします。

北村" | jq -Rr @uri \
| awk '{
	printf "%s%s", $0,"%0D%0A"
}'
}


echo_greeding_base "$(morningCall)"
