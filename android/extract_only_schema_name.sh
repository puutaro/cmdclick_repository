#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=""
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=extract_only_schema_name.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
echo '
// webview setting
onAdBlock="INHERIT"
terminalFontZoom=""
terminalFontColor=""
terminalColor=""
terminalOutputMode="NORMAL"
noScrollSaveUrls=""
// long press setting
srcImageAnchorLongPressMenuFilePath=""
srcAnchorLongPressMenuFilePath=""
imageLongPressMenuFilePath=""
// startup setting
onUrlLaunchMacro="RECENT"
onAutoExec="ON"
execJsOrHtmlPath=""
// list setting
onUpdateLastModify="OFF"
// webview extra setting
defaultMonitorFile="term_1"
disableShowToolbarWhenHighlight="OFF"
onTermBackendWhenStart="OFF"
onTermVisibleWhenKeyboard="OFF"
onTermShortWhenLoad="OFF"
// history setting
homeScriptUrlsPath=`${preferenceSettingsDirPath}/homeScriptUrlsPath.txt`
ignoreHistoryPaths=""
historySwitch="INHERIT"
urlHistoryOrButtonExec="INHERIT"
' | awk -v excludeSchama="${excludeSchama}"\
 'BEGIN {
 	onExclude = 0
 	}{
	gsub(/^[ \t]+/, "", $0)
	gsub(/[ \t]+$/, "", $0)
	if(!$0) next
	if($0 !~ /^\/\//) next
	gsub(/^[/]+/, "", $0)
	gsub(/^[ \t]+/, "", $0)
	print $0
}'
#  | xclip -selection c
# con="$(xclip -selection c -o)"
# echo "${con}"
# sleep 0.2
# echo "${con}"  | xclip -selection c
