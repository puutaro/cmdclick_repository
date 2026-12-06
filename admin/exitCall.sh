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
scriptFileName=exitCall.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
. "$HOME/Desktop/share/shell/cmdclick/import/echo_greeding_base.sh"


exitCall(){
echo "お疲れ様です。
在宅勤務を終了します。

■作業時間
$(date '+%H:%M' -d "-4 hour") - $(get_current_time)

■作業内容
・

よろしくお願いいたします。

北村" | jq -Rr @uri \
| awk '{
	printf "%s%s", $0,"%0D%0A"
}'
}

echo_greeding_base "$(exitCall)"
