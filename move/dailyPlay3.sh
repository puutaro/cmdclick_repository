#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=launch!!kill"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=dailyPlay3.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=launch
PLAY_URL_PATH=/home/vubabu/デスクトップ/share/shell/cmdclick/move/dailyPlayDir/playList/kureyonShinchan.txt
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

mkdir_parent(){
	mkdir -p "$(dirname "${1}")"
}

if [ ! -f "${PLAY_URL_PATH}"  ];then
	echo "PLAY_URL_PATH not found: ${PLAY_URL_PATH}"
	exit 1
fi
readonly CLEAN_NAME="${scriptFileName//[^a-zA-Z_]/}"
readonly CUR_DIR_PATH=$(cd "$(dirname "${0}")" && pwd)
readonly FANNEL_DIR_PATH="${CUR_DIR_PATH}/dailyPlayDir"
readonly PLAY_LIST_ID="$(basename "${PLAY_URL_PATH%.*}")"
readonly PLAY_URL_JS_REL="js/videoIds_${PLAY_LIST_ID}.js"
readonly PLAY_URL_JS_PATH="${FANNEL_DIR_PATH}/${PLAY_URL_JS_REL}"
readonly PORT=8000
readonly PID_FILE="${FANNEL_DIR_PATH}/pid/.server_${CLEAN_NAME}.pid"
readonly MAX_JOBS=10

launch(){
	kill_server

	local html_extend=".html"
	local daily_play_html_name="dailyPlay"
	local src_html_dir_path="${FANNEL_DIR_PATH}/html/${daily_play_html_name}${html_extend}"
	local dest_html_con=$(\
		cat "${src_html_dir_path}" \
		| sed 's|__VIDEO_IDS_JS__|'$(basename "${PLAY_URL_JS_PATH}")'|g' \
		| sed 's|__PLAY_LIST_ID__|'${PLAY_LIST_ID}'|g'
	)
	local tmp_html_dir_name="tmpHtml"
	local tmp_html_dir_path="${FANNEL_DIR_PATH}/${tmp_html_dir_name}"
	local dest_html_name="${daily_play_html_name}_${CLEAN_NAME}${html_extend}"
	local dest_html_path="${tmp_html_dir_path}/${dest_html_name}"
	echo "${dest_html_con}" >"${dest_html_path}"

	cd "${FANNEL_DIR_PATH}"
	python3 -m http.server "${PORT}" &
	echo $! > "${PID_FILE}"

	local ver
	ver=$(stat -c %Y "${dest_html_path}" 2>/dev/null || date +%s)
	local url="http://127.0.0.1:${PORT}/${tmp_html_dir_name}/${dest_html_name}?v=${ver}"
	echo "${url}"

	# サーバーの立ち上がりを少し待ってからデフォルトブラウザで開く
	sleep 0.5
	xdg-open "${url}" >/dev/null 2>&1 &
}

kill_server(){
	# 1. PIDファイルから停止
	if [ -f "${PID_FILE}" ]; then
		local pid
		pid=$(cat "${PID_FILE}")
		if kill -0 "${pid}" 2>/dev/null; then
			kill "${pid}"
			echo "Stopped server (PID: ${pid})"
		fi
		rm -f "${PID_FILE}"
	fi

	# 2. 念のためポート8000番の http.server を掃除
	pkill -f "python3 -m http.server ${PORT}" 2>/dev/null || true
}


case "${mode}" in
	launch)
		launch;;
	kill)
		kill_server;;
esac
