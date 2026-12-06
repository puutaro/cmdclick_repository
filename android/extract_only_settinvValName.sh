#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=""
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=extract_only_settinvValName.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
excludeSchama="aaaah"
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
	# print "onExclude "onExclude
	if($0 ~ /^\/\//){
		# print "swith 0"
		onExclude = 0
	}
	if(onExclude){
		next
	}
	excludeSchamaRegex = excludeSchama
	if(\
		$0 ~ /^\/\// \
		&& $0 ~ excludeSchamaRegex \
	){
		# print "$$ history"
		onExclude = 1
		next
	}
	if($0 ~ /^\/\//){
		print $0
		next
	}
	onlyValName = gensub(/([a-zA-Z0-9_]+)=.*/, "\\1", "1", $0)
	print onlyValName","
}' | xclip -selection c
con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo "${con}"  | xclip -selection c
