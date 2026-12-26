#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=build_videoIdsjs!seiri"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=dailyPlayListMaker.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=build_videoIdsjs
PLAY_URL_PATH=/home/haumi/デスクトップ/share/shell/cmdclick/move/dailyPlayDir/playList/kureyonShinchan.txt
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

ACTIVATE_SCRIPT="${HOME}/venv/bin/activate"
source "${ACTIVATE_SCRIPT}"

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

require_play_url_file(){
	if [ -z "${PLAY_URL_PATH}" ] || [ ! -f "${PLAY_URL_PATH}" ]; then
		echo "PLAY_URL_PATH が見つかりません: ${PLAY_URL_PATH}" >&2
		return 1
	fi
}

sort_and_uniq(){
	require_play_url_file || return 1
	cat "${PLAY_URL_PATH}" \
	| aku trm  | sort -u
}
format_hms(){
	awk '{
		sec = int($1 + 0);
		if (sec < 0) sec = 0;
		h = int(sec / 3600);
		m = int((sec % 3600) / 60);
		s = sec % 60;
		printf "%02d:%02d:%02d\n", h, m, s;
	}'
}

fetch_meta_with_ytdlp(){
	local video_id="$1"
	local err_file="$2"
	local url="https://www.dailymotion.com/video/${video_id}"
	local title duration_sec hms

	{
		IFS= read -r title
		IFS= read -r duration_sec
	} < <(yt-dlp --no-warnings --no-playlist --skip-download \
		--print "%(title)s" \
		--print "%(duration)s" \
		"${url}" 2>>"${err_file}")

	# 念のため末尾に \t数字 が残っていた場合の保険
	if [ -z "${duration_sec}" ] && [[ "${title}" =~ ^(.*)\\t([0-9]+(\.[0-9]+)?)$ ]]; then
		title="${BASH_REMATCH[1]}"
		duration_sec="${BASH_REMATCH[2]}"
	fi

	if [ -z "${title}" ] || [ "${title}" = "NA" ]; then
		title="${video_id}"
	fi
	if ! [[ "${duration_sec}" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
		duration_sec=0
	fi
	hms=$(printf '%s\n' "${duration_sec}" | format_hms)

	jq -nc --arg id "${video_id}" --arg title "${title}" --arg time "${hms}" \
		'{id: $id, title: $title, time: $time}'
}

wait_for_slot(){
	local limit="$1"
	while [ "$(jobs -rp | wc -l)" -ge "${limit}" ]; do
		sleep 0.1
	done
}

build_video_ids_js(){
	if ! command -v yt-dlp >/dev/null 2>&1; then
		echo "yt-dlp が見つかりません。" >&2
		return 1
	fi
	if ! command -v jq >/dev/null 2>&1; then
		echo "jq が見つかりません。" >&2
		return 1
	fi

	mkdir_parent "${PLAY_URL_JS_PATH}"

	local work_dir
	work_dir=$(mktemp -d "${TMPDIR:-/tmp}/daily_build.XXXXXX")
	trap 'rm -rf "${work_dir}"' RETURN

	local err_file="${work_dir}/ytdlp.err"
	local tmp_out="${PLAY_URL_JS_PATH}.tmp.$$"
	: > "${err_file}"

	local ids
	ids=$(sort_and_uniq | sed 's|https\://www\.dailymotion\.com/video/||g')
	local ids_total=$(echo "${ids}" | wc -l)

	local idx=0
	local vid seq part_file
	while IFS= read -r vid; do
		[ -z "${vid}" ] && continue
		idx=$((idx + 1))
		seq=$(printf '%06d' "${idx}")
		wait_for_slot "${MAX_JOBS}"

		part_file="${work_dir}/part_${seq}.jsonl"
		(
			echo "Fetching metadata [${seq}/${ids_total}]: ${vid}" >&2
			meta_json=$(fetch_meta_with_ytdlp "${vid}" "${err_file}")
			printf '%s\t%s\n' "${seq}" "${meta_json}" > "${part_file}"
		) &
	done <<EOF
${ids}
EOF

	wait

	{
		printf 'window.videoIds = '
		LC_ALL=C sort -t$'\t' -k1,1 "${work_dir}"/part_*.jsonl 2>/dev/null \
			| cut -f2- \
			| jq -s '.'
		printf ';\n'
	} > "${tmp_out}"

	mv "${tmp_out}" "${PLAY_URL_JS_PATH}"

	if [ -s "${err_file}" ]; then
		echo "--- yt-dlp warnings/errors (tail) ---" >&2
		tail -n 20 "${err_file}" >&2
	fi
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
	build_videoIdsjs)
		build_video_ids_js
		;;
	kill)
		kill_server;;
esac
