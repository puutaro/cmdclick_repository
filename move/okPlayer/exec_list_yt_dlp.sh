#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=list_yt_dlp.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
PLAY_LIST_PATH=/home/haumi/デスクトップ/share/shell/cmdclick/move/okPlayer/playList/creyonSinchan.txt
SAVE_DIR=/home/haumi/デスクトップ/share/shell/cmdclick/move/okPlayer/mp4
NICONICO_COOKIES_FILE=
NICONICO_USER=
NICONICO_PASS=
APPEND_ID_TO_FILENAME=ON
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly first_arg="${1:-}"
case "${first_arg}" in
	"");;
	*)
		PLAY_LIST_PATH="${first_arg}"
		;;
esac
if [ ! -f "${PLAY_LIST_PATH}" ];then
	echo "PLAY_LIST_PATH not found ${PLAY_LIST_PATH}"
	exit 0
fi
readonly second_arg="${2:-}"
case "${second_arg}" in
	"");;
	*)
		SAVE_DIR="${second_arg}"
		;;
esac
if [ ! -d "${SAVE_DIR}" ];then
	echo "SAVE_DIR not found ${SAVE_DIR}"
	exit 0
fi
ACTIVATE_SCRIPT="${HOME}/venv/bin/activate"
source "${ACTIVATE_SCRIPT}"

BASE_DIR="${HOME}/デスクトップ/share/shell/cmdclick/move/okPlayer"
LOG_DIR="${BASE_DIR}/log"
readonly CLEAN_NAME="${scriptFileName//[^a-zA-Z_]/}"
PLAY_LIST_NAME="$(basename "${PLAY_LIST_PATH%.*}")"
PLAY_LIST_ID="${CLEAN_NAME}_${PLAY_LIST_NAME}"
ARCHIVE_FILE_PATH="${LOG_DIR}/${PLAY_LIST_ID}.archive.txt"
LOG_FILE_PATH="${LOG_DIR}/${PLAY_LIST_ID}.tsv"

readonly MAX_TRIES=3
readonly RETRY_WAIT_SEC=3

mkdir -p "${LOG_DIR}" "${SAVE_DIR}"
touch "${ARCHIVE_FILE_PATH}" "${LOG_FILE_PATH}"

trim_line() {
	local s="$1"
	s="${s//$'\r'/}"
	s="${s#"${s%%[![:space:]]*}"}"
	s="${s%"${s##*[![:space:]]}"}"
	printf '%s' "${s}"
}

sanitize_title() {
	local raw="$1"
	local cleaned
	cleaned="${raw//[$'\r\n\t']/ }"
	# 指定文字 / [ ] # $ & " ' ` * と半角/全角スペースをすべて _ に置換
	cleaned="${cleaned//[\/\[\]#\$\&\"\'\`*  ]/_}"
	printf '%s' "${cleaned}"
}

append_log() {
	local progress="$1"
	local status="$2"
	local url="$3"
	local title="$4"
	local output_path="$5"
	local ts
	ts="$(date '+%Y-%m-%dT%H:%M:%S%z')"
	printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
		"${ts}" "${progress}" "${status}" "${url}" "${title}" "${output_path}" >> "${LOG_FILE_PATH}"
}

# 戻り値: "extractor video_id" を標準出力へ出す
extract_video_id() {
	local url="$1"
	local clean_url="${url%%[?#]*}"
	local re_ok='^https?://ok\.ru/video/([0-9]+)'
	local re_yt_q='[?&]v=([A-Za-z0-9_-]{6,})'
	local re_yt_short='^https?://(www\.)?youtu\.be/([A-Za-z0-9_-]{6,})'
	local re_yt_path='^https?://(www\.|m\.)?youtube\.com/(shorts|embed|live)/([A-Za-z0-9_-]{6,})'
	local re_dm='^https?://(www\.)?dailymotion\.com/video/([A-Za-z0-9]+)'
	local re_dai='^https?://dai\.ly/([A-Za-z0-9]+)'
	local re_nico='^https?://(www\.|sp\.)?nicovideo\.jp/watch/([a-z]{2}[0-9]+|[0-9]+)'
	local re_nico_short='^https?://nico\.ms/([a-z]{2}[0-9]+|[0-9]+)'

	if [[ "${url}" =~ ${re_ok} ]]; then
		printf 'ok.ru %s' "${BASH_REMATCH[1]}"
		return 0
	fi
	if [[ "${url}" =~ ${re_yt_q} ]]; then
		printf 'youtube %s' "${BASH_REMATCH[1]}"
		return 0
	fi
	if [[ "${clean_url}" =~ ${re_yt_short} ]]; then
		printf 'youtube %s' "${BASH_REMATCH[2]}"
		return 0
	fi
	if [[ "${clean_url}" =~ ${re_yt_path} ]]; then
		printf 'youtube %s' "${BASH_REMATCH[3]}"
		return 0
	fi
	if [[ "${clean_url}" =~ ${re_dm} ]]; then
		printf 'dailymotion %s' "${BASH_REMATCH[2]}"
		return 0
	fi
	if [[ "${clean_url}" =~ ${re_dai} ]]; then
		printf 'dailymotion %s' "${BASH_REMATCH[1]}"
		return 0
	fi
	if [[ "${clean_url}" =~ ${re_nico} ]]; then
		printf 'niconico %s' "${BASH_REMATCH[2]}"
		return 0
	fi
	if [[ "${clean_url}" =~ ${re_nico_short} ]]; then
		printf 'niconico %s' "${BASH_REMATCH[1]}"
		return 0
	fi

	return 1
}

build_auth_args() {
	local site="$1"
	AUTH_ARGS=()

	if [[ "${site}" == "niconico" ]]; then
		if [[ -n "${NICONICO_COOKIES_FILE:-}" && -f "${NICONICO_COOKIES_FILE}" ]]; then
			AUTH_ARGS+=(--cookies "${NICONICO_COOKIES_FILE}")
		elif [[ -n "${NICONICO_USER:-}" && -n "${NICONICO_PASS:-}" ]]; then
			AUTH_ARGS+=(--username "${NICONICO_USER}" --password "${NICONICO_PASS}")
		fi
	fi
}

fetch_title_with_retry() {
	local url="$1"
	local site="$2"
	local progress="$3"
	local attempt=1
	local raw_title=""

	build_auth_args "${site}"

	while (( attempt <= MAX_TRIES )); do
		raw_title="$(yt-dlp \
			--no-playlist \
			--no-warnings \
			--retries 3 \
			--fragment-retries 3 \
			"${AUTH_ARGS[@]}" \
			--print "%(title)s" \
			"${url}" 2>/dev/null | head -n 1)"
		raw_title="$(trim_line "${raw_title}")"

		if [[ -n "${raw_title}" ]]; then
			printf '%s' "${raw_title}"
			return 0
		fi

		if (( attempt < MAX_TRIES )); then
			echo "[${progress}] [RETRY_TITLE ${attempt}/${MAX_TRIES}] ${url}" >&2
			sleep "${RETRY_WAIT_SEC}"
		fi
		attempt=$((attempt + 1))
	done

	return 1
}

download_with_retry() {
	local url="$1"
	local site="$2"
	local output_path="$3"
	local progress="$4"
	local attempt=1
	local format_expr="bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/bv*+ba/b"

	if [[ "${site}" == "ok.ru" ]]; then
		format_expr="hd/full/sd/best[ext=mp4]/best"
	fi

	build_auth_args "${site}"

	while (( attempt <= MAX_TRIES )); do
		if yt-dlp \
			--no-playlist \
			--no-warnings \
			--retries 3 \
			--fragment-retries 3 \
			--retry-sleep 2 \
			"${AUTH_ARGS[@]}" \
			--format "${format_expr}" \
			--merge-output-format mp4 \
			--download-archive "${ARCHIVE_FILE_PATH}" \
			--no-overwrites \
			--output "${output_path}" \
			"${url}"; then
			return 0
		fi

		if (( attempt < MAX_TRIES )); then
			echo "[${progress}] [RETRY_DL ${attempt}/${MAX_TRIES}] ${url}" >&2
			sleep "${RETRY_WAIT_SEC}"
		fi
		attempt=$((attempt + 1))
	done

	return 1
}

TARGET_URLS=()
while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
	url="$(trim_line "${raw_line}")"
	if [[ -z "${url}" || "${url}" == \#* ]]; then
		continue
	fi
	TARGET_URLS+=("${url}")
done < "${PLAY_LIST_PATH}"

total="${#TARGET_URLS[@]}"
if (( total == 0 )); then
	echo "[0/0] [INFO] 対象URLがありません: ${PLAY_LIST_PATH}"
	exit 0
fi

done_count=0
skip_count=0
err_count=0

idx=0
for url in "${TARGET_URLS[@]}"; do
	idx=$((idx + 1))
	progress="${idx}/${total}"

	archive_key="$(extract_video_id "${url}")" || {
		echo "[${progress}] [SKIP_INVALID] ${url}"
		append_log "${progress}" "SKIP_INVALID" "${url}" "" ""
		skip_count=$((skip_count + 1))
		continue
	}

	site="${archive_key%% *}"
	video_id="${archive_key#* }"

	if grep -qxF "${archive_key}" "${ARCHIVE_FILE_PATH}"; then
		echo "[${progress}] [SKIP_ARCHIVED] ${url}"
		append_log "${progress}" "SKIP_ARCHIVED" "${url}" "" ""
		skip_count=$((skip_count + 1))
		continue
	fi

	raw_title="$(fetch_title_with_retry "${url}" "${site}" "${progress}")" || {
		echo "[${progress}] [ERROR_TITLE] ${url}"
		append_log "${progress}" "ERROR_TITLE" "${url}" "" ""
		err_count=$((err_count + 1))
		continue
	}

	safe_title="$(sanitize_title "${raw_title}")"
	if [[ "${APPEND_ID_TO_FILENAME:-ON}" == "ON" ]]; then
		output_path="${SAVE_DIR}/${safe_title}__${video_id}.mp4"
	else
		output_path="${SAVE_DIR}/${safe_title}.mp4"
	fi

	echo "[${progress}] [START] ${url} -> ${output_path}"
	append_log "${progress}" "START" "${url}" "${safe_title}" "${output_path}"

	if download_with_retry "${url}" "${site}" "${output_path}" "${progress}"; then
		echo "[${progress}] [DONE] ${output_path}"
		append_log "${progress}" "DONE" "${url}" "${safe_title}" "${output_path}"
		done_count=$((done_count + 1))
	else
		echo "[${progress}] [ERROR_DL] ${url}"
		append_log "${progress}" "ERROR_DL" "${url}" "${safe_title}" "${output_path}"
		err_count=$((err_count + 1))
	fi
done

echo "[${total}/${total}] [SUMMARY] done=${done_count} skip=${skip_count} error=${err_count}"