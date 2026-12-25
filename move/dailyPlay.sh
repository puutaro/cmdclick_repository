#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=launch!build_videoIdsjs!seiri!kill"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=dailyPlay.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=build_videoIdsjs
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


readonly CUR_DIR_PATH=$(dirname "${0}")
readonly FANNEL_DIR_PATH="${CUR_DIR_PATH}/dailyPlayDir"
readonly PLAY_URL_PATH="${FANNEL_DIR_PATH}/txt/videoUrls.txt"
readonly PLAY_URL_JS_PATH="${FANNEL_DIR_PATH}/js/videoIds.js"
readonly META_CACHE_PATH="${FANNEL_DIR_PATH}/cache/videoMeta.jsonl"
readonly PORT=8000
readonly PID_FILE="${FANNEL_DIR_PATH}/pid/.server.pid"
readonly MAX_JOBS=10

sort_and_uniq(){
	cat "${PLAY_URL_PATH}" \
			| aku trm \
			| sort -u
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
	local url="https://www.dailymotion.com/video/${video_id}"
	local raw title duration_sec hms

	raw=$(yt-dlp --no-warnings --no-playlist --skip-download \
		--print "%(title)s\t%(duration)s" \
		"${url}" 2>/dev/null | head -n 1)

	title=$(printf '%s' "${raw}" | cut -f1)
	duration_sec=$(printf '%s' "${raw}" | cut -f2)

	if [ -z "${title}" ]; then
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
	mkdir -p "$(dirname "${PLAY_URL_JS_PATH}")" "$(dirname "${META_CACHE_PATH}")"
	touch "${META_CACHE_PATH}"

	local work_dir
	work_dir=$(mktemp -d "${FANNEL_DIR_PATH}/cache/.build.XXXXXX")
	trap 'rm -rf "${work_dir}"' RETURN

	local cache_tsv="${work_dir}/cache.tsv"
	local ordered_jsonl="${work_dir}/ordered.jsonl"
	local missing_list="${work_dir}/missing.tsv"
	local tmp_cache="${META_CACHE_PATH}.tmp.$$"
	local tmp_out="${PLAY_URL_JS_PATH}.tmp.$$"

	: > "${cache_tsv}"
	: > "${ordered_jsonl}"
	: > "${missing_list}"

	# 既存キャッシュを id -> compact JSON の TSV に変換（重複IDは先頭優先）
	jq -rc 'select(.id != null and .id != "") | [.id, (tojson)] | @tsv' \
		"${META_CACHE_PATH}" 2>/dev/null \
		| awk -F'\t' '!seen[$1]++ { print $1 "\t" $2 }' > "${cache_tsv}"

	local ids
	ids=$(sort_and_uniq | sed 's/https\:\/\/www\.dailymotion\.com\/video\///g')

	local idx=0
	local vid cached_json
	while IFS= read -r vid; do
		[ -z "${vid}" ] && continue
		idx=$((idx + 1))

		cached_json=$(awk -F'\t' -v target="${vid}" '$1 == target { print $2; exit }' "${cache_tsv}")
		if [ -n "${cached_json}" ]; then
			printf '%06d\t%s\n' "${idx}" "${cached_json}" >> "${ordered_jsonl}"
		else
			printf '%06d\t%s\n' "${idx}" "${vid}" >> "${missing_list}"
		fi
	done <<EOF
${ids}
EOF

	local seq vid_job part_file
	while IFS=$'\t' read -r seq vid_job; do
		[ -z "${vid_job}" ] && continue
		wait_for_slot "${MAX_JOBS}"

		part_file="${work_dir}/part_${seq}.jsonl"
		(
			echo "Fetching metadata: ${vid_job}" >&2
			meta_json=$(fetch_meta_with_ytdlp "${vid_job}")
			printf '%s\t%s\n' "${seq}" "${meta_json}" > "${part_file}"
		) &
	done < "${missing_list}"

	wait

	cat "${work_dir}"/part_*.jsonl 2>/dev/null >> "${ordered_jsonl}" || true

	LC_ALL=C sort -t$'\t' -k1,1 "${ordered_jsonl}" \
		| cut -f2- > "${tmp_cache}"

	mv "${tmp_cache}" "${META_CACHE_PATH}"

	{
		printf 'window.videoIds = '
		jq -s '.' "${META_CACHE_PATH}"
		printf ';\n'
	} > "${tmp_out}"

	mv "${tmp_out}" "${PLAY_URL_JS_PATH}"
}

launch(){
	kill_server

	cd "${FANNEL_DIR_PATH}"
	python3 -m http.server "${PORT}" &
	echo $! > "${PID_FILE}"

	local url="http://localhost:${PORT}/daily.html"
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

seiri(){
	local con=$(sort_and_uniq)
	echo "${con}" \
		> "${PLAY_URL_PATH}"
}

case "${mode}" in
	launch)
		launch;;
	build_videoIdsjs)
		build_video_ids_js
		;;
	seiri)
		seiri
		;;
	kill)
		kill_server;;
esac
