#!/bin/bash


### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
shellExecEnv="UBUNTU"
ubuntuExecMode="background"
ubuntuOutputFile="term_1"
terminalDo="ON"
editExecute="ALWAYS"
terminalSizeType="OFF"
terminalOutputMode="NORMAL"
onUpdateLastModify="ON"
historySwitch="INHERIT"
urlHistoryOrButtonExec="INHERIT"
onAdBlock="INHERIT"
onTermBackendWhenStart="OFF"
onTermVisibleWhenKeyboard="OFF"
onTermShortWhenLoad="OFF"
srcImageAnchorLongPressMenuFilePath="${01}/${001}/longPressMenuDir/srcImageAnchorLongPressMenu.txt"
srcAnchorLongPressMenuFilePath="${01}/${001}/longPressMenuDir/srcAnchorLongPressMenu.txt"
imageLongPressMenuFilePath="${01}/${001}/longPressMenuDir/imageLongPressMenu.txt"
noScrollSaveUrls="${01}/${001}/settings/noScrollSaveUrls.txt"
overrideItemClickExec="ON"
onUrlHistoryRegister="ON"
defaultMonitorFile="term_1"
ignoreHistoryPaths=""
execJsOrHtmlPath=""
terminalFontZoom=""
terminalColor=""
terminalFontColor=""
execPlayBtnLongPress=""
execEditBtnLongPress=""
setReplaceVariables=""
setVariableTypes="execFore:BTN:HL=cmd=bash '${0}' fore!label=this"
setVariableTypes="execBack:BTN:HL=cmd=bashb '${0}' back!label=this"
setVariableTypes="execReplace:BTN:HL=cmd=bashb '${0}' execReplace!label=this"
beforeCommand=""
afterCommand=""
scriptFileName="bash_test.sh"
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
execFore=""
execBack=""
execReplace=""
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


endlessleyEcho(){
	local prefix="${1}"
	for i in $(seq 1 1000);
	do
		echo "${prefix} backecho "
		sleep 2
	done
}

function toast(){
	MONITOR_DIR_PATH="${MONITOR_DIR_PATH}" \
    APP_DIR_PATH="${APP_DIR_PATH}" \
    echo \
    "MONITOR_DIR_PATH: ${MONITOR_DIR_PATH}
    APP_DIR_PATH: ${APP_DIR_PATH}" \
    >> "${MONITOR_DIR_PATH}/term_1"
	echo \
		"intentType=toast,
		message=test,
		span=long,"  \
	> "${INTENT_MONITOR_PATH}" 
}

function execNormal(){
	echo "### backgorund test"

	endlessleyEcho "back" &

	echo $USER
	echo $SHELL
	ls
	echo "${1}" "${2}"
	echo end

	endlessleyEcho "front"
};

function echoReplaceVar(){
	echo "###"
	local fannel_dir_name0=$(basename "${0}" | sed 's/\.sh/Dir/')
	local fannel_dir_path0="$(dirname "${0}")/${fannel_dir_name0}"
	echo "fannel_dir_path0: ${fannel_dir_path0}"
	local replace_vars_con="$(get_rvar "${fannel_dir_path0}")"
	echo "replace_vars_con: ${replace_vars_con}"
	local app_root_path="$(\
		get_rvar \
			"${replace_vars_con}" \
			'${00}' \
			"${fannel_dir_path0}"\
	)"
	local fannel_shell_path="$(\
		get_rvar \
			"${replace_vars_con}" \
			'${0}' \
			"${fannel_dir_path0}"\
	)"
	local fannel_shell_name="$(\
		get_rvar \
			"${replace_vars_con}" \
			'${02}' \
			"${fannel_dir_path0}"\
	)"
	local current_app_dir_path="$(\
		get_rvar \
			"${replace_vars_con}" \
			'${01}' \
			"${fannel_dir_path0}"\
	)"
	local fannel_dir_name="$(\
		get_rvar \
			"${replace_vars_con}" \
			'${001}' \
			"${fannel_dir_path0}"\
	)"
	echo "app_root_path: ${app_root_path}"
	echo "fannel_shell_path: ${fannel_shell_path}"
	echo "fannel_shell_name: ${fannel_shell_name}"
	echo "current_app_dir_path: ${current_app_dir_path}"
	echo "fannel_dir_name: ${fannel_dir_name}"
}


FIRST_ARG="${1:-}"

case "${FIRST_ARG}" in
	"fore") 
		toast 
		;;
	"back") 
		execNormal
		;;
	"execReplace")
		echoReplaceVar
		;;
	"")
		execNormal
		;;
esac
