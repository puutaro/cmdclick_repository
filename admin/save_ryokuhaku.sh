#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=save_ryokuhaku.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

readonly CURRENT_DIR_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SAVE_RYOKUHAKU_DIR="${CURRENT_DIR_PATH}/save_ryokuhakuDir"
readonly COMPRESS_SAKUHIN="${SAVE_RYOKUHAKU_DIR}/compress_sakuhin.sh"

readonly TARGET_SAVE_DIR="/home/haumi/デスクトップ/share/shousetu/作品"
readonly TARGET_SAVE_PARENT_DIR="$(dirname "${TARGET_SAVE_DIR}")"
readonly FILE_COUNT="$(find "${TARGET_SAVE_DIR}" -type f | wc -l | tr -d ' ')"

readonly GIT_REPO_NAME="ryokuhaku"
readonly GIT_REPO_DIR_PATH="${TARGET_SAVE_PARENT_DIR}/${GIT_REPO_NAME}"
readonly DEST_SAVE_DIR_NAME="saves"
readonly GIT_SAVE_DIR_PATH="${GIT_REPO_DIR_PATH}/${DEST_SAVE_DIR_NAME}"
mkdir -p "${GIT_SAVE_DIR_PATH}"

readonly PREV_SRC_SIZE_BYTE_TXT_PATH="${GIT_SAVE_DIR_PATH}/prevSrcSizeBytes.txt"
readonly PREV_SRC_SIZE_BYTE="$(cat "${PREV_SRC_SIZE_BYTE_TXT_PATH}" 2>/dev/null || echo 0)"

readonly SRC_SIZE_BYTES="$(du -sb "${TARGET_SAVE_DIR}" | cut -f1)"
if [ "${SRC_SIZE_BYTES}" = "${PREV_SRC_SIZE_BYTE}" ]; then
	echo "src size byte size is same"
	exit 0
fi
readonly SRC_SIZE_HUMAN="$(du -sh "${TARGET_SAVE_DIR}" | cut -f1)"

# 対象ディレクトリ内の最新更新ファイル名を取得（隠しファイル除外）
readonly LATEST_FILE_NAME="$(\
	find "${TARGET_SAVE_DIR}" \
		-type f \
		-not -path '*/.*' \
		-printf '%T@ %f\n' \
	| sort -nr \
	| head -n 1 \
	| cut -d' ' -f2-\
)"
readonly LATEST_FILE_LABEL="${LATEST_FILE_NAME:-none}"

readonly TMP_SUFFIX="_tmp"
readonly ARCHIVE_NAME="ryokuhaku_archive"
readonly TMP_DIR_NAME="${ARCHIVE_NAME}${TMP_SUFFIX}"
readonly TMP_DIR_PATH="${TARGET_SAVE_PARENT_DIR}/${TMP_DIR_NAME}"

readonly SEVEN_ZIP_EXTEND=".7z"
readonly TMP_ARCHIVE_PATH="${TMP_DIR_PATH}/${TMP_DIR_NAME}${SEVEN_ZIP_EXTEND}"
readonly SAVE_SAKUNIN_DIR="${TARGET_SAVE_PARENT_DIR}/save_作品"

trap 'rm -rf "${TMP_DIR_PATH}"' EXIT

rm_and_make_tmp_dir() {
	rm -rf "${TMP_DIR_PATH}"
	mkdir -p "${TMP_DIR_PATH}"
}

rm_and_make_tmp_dir

bash "${COMPRESS_SAKUHIN}" \
	"${TARGET_SAVE_DIR}" \
	"${TMP_DIR_NAME}"

# 圧縮後のサイズと圧縮率（元の何%になったか）を計算
readonly ARCHIVE_SIZE_BYTES="$(du -sb "${TMP_ARCHIVE_PATH}" | cut -f1)"
readonly ARCHIVE_SIZE_HUMAN="$(du -sh "${TMP_ARCHIVE_PATH}" | cut -f1)"
readonly COMPRESS_RATIO="$(awk -v src="${SRC_SIZE_BYTES}" -v dst="${ARCHIVE_SIZE_BYTES}" 'BEGIN { if (src > 0) printf "%.1f%%", (dst / src) * 100; else print "0.0%" }')"

mkdir -p "${SAVE_SAKUNIN_DIR}"

readonly TIME_PREFIX="$(date '+%Y%m%d_%H%M%S')"
cp_dest(){
	local dest_file_path="${1}"
	cp -avf \
		"${TMP_ARCHIVE_PATH}" \
		"${dest_file_path}"
}
cp_dest \
	"${SAVE_SAKUNIN_DIR}/${ARCHIVE_NAME}_${TIME_PREFIX}${SEVEN_ZIP_EXTEND}"

culc_cur_week_start_end(){
	# 今日の曜日を取得 (1:月曜 〜 7:日曜)
	local dow=$(date +%u)
	# 開始日（月曜日）と終了日（日曜日）を算出
	local start_date=$(date -d "-$((dow - 1)) days" +%Y-%m-%d)
	local end_day=$(date -d "+$((7 - dow)) days" +%d)
	echo "${start_date}_${end_day}"
}
make_year_month_relative_path(){
	local dow=$(date +%u)
	local year=$(date -d "-$((dow - 1)) days" +%Y)
	local month=$(date -d "-$((dow - 1)) days" +%m)
	echo "${year}/${month}"
}
readonly YEAR_MONTH_DIR_PATH="${GIT_SAVE_DIR_PATH}/$(make_year_month_relative_path)"
readonly WEEK_START_END=$(culc_cur_week_start_end)
readonly WEEK_START_END_PATH="${YEAR_MONTH_DIR_PATH}/${WEEK_START_END}"
mkdir -p "${WEEK_START_END_PATH}"

readonly ARCHIVE_SAVE_NAME="${ARCHIVE_NAME}_${WEEK_START_END}${SEVEN_ZIP_EXTEND}"
readonly ARCHIVE_SAVE_PATH="${WEEK_START_END_PATH}/${ARCHIVE_SAVE_NAME}"
# 前回の分割ファイルが残っていると破損の原因になるため削除してから分割圧縮
rm -f "${ARCHIVE_SAVE_PATH}"*
7z a -v20m -mx=0 \
	"${ARCHIVE_SAVE_PATH}" \
	"${TMP_ARCHIVE_PATH}"

# 分割ファイル数と合計サイズを取得
mapfile -d '' SPLIT_FILES < <(find "${WEEK_START_END_PATH}" -maxdepth 1 -type f -name "${ARCHIVE_SAVE_NAME}.*" -print0)

readonly SPLIT_FILE_COUNT="${#SPLIT_FILES[@]}"
readonly SPLIT_TOTAL_SIZE="$(du -ch "${SPLIT_FILES[@]}" | tail -n 1 | cut -f1)"

readonly EXEC_DATETIME="$(date '+%Y-%m-%d %H:%M:%S')"
readonly DELTA_SIZE_STR="${SRC_SIZE_HUMAN} -> ${ARCHIVE_SIZE_HUMAN} (${COMPRESS_RATIO})"
readonly COMMIT_MSG="${EXEC_DATETIME}, latest: ${LATEST_FILE_LABEL}, ${FILE_COUNT} files, ${DELTA_SIZE_STR}, ${SPLIT_FILE_COUNT} 7zips, ${SPLIT_TOTAL_SIZE}"

# CSV出力設定
readonly CSV_FILE_PATH="${WEEK_START_END_PATH}/history_${WEEK_START_END}.csv"
readonly CSV_HEADER="date,latest,files,delta_size,7zips,split_total_size"

# ファイル名内のダブルクォーテーションをエスケープしてCSV安全にする
readonly ESCAPED_LATEST="\"${LATEST_FILE_LABEL//\"/\"\"}\""
readonly NEW_CSV_ROW="${EXEC_DATETIME},${ESCAPED_LATEST},${FILE_COUNT},\"${DELTA_SIZE_STR}\",${SPLIT_FILE_COUNT},${SPLIT_TOTAL_SIZE}"

update_history_csv() {
	local tmp_csv="${TMP_DIR_PATH}/history.csv.tmp"

	if [[ -f "${CSV_FILE_PATH}" ]]; then
		{
			echo "${CSV_HEADER}"
			echo "${NEW_CSV_ROW}"
			# 既存CSVの2行目以降（過去データ）を結合
			tail -n +2 "${CSV_FILE_PATH}"
		} > "${tmp_csv}"
	else
		{
			echo "${CSV_HEADER}"
			echo "${NEW_CSV_ROW}"
		} > "${tmp_csv}"
	fi

	mv "${tmp_csv}" "${CSV_FILE_PATH}"
}

update_history_csv

# savesディレクトリ直下に全履歴を集約
readonly ALL_HISTORY_CSV_PATH="${GIT_SAVE_DIR_PATH}/history_all.csv"

merge_all_history_csv() {
	local tmp_all_csv="${TMP_DIR_PATH}/history_all.csv.tmp"

	{
		echo "${CSV_HEADER}"
		# saves配下の各週ディレクトリ(深さ3)にある history_*.csv から2行目以降を抽出して降順ソート
		find "${GIT_SAVE_DIR_PATH}" \
			-mindepth 3 \
			-maxdepth 3 \
			-type f \
			-name "history_*.csv" \
			-exec tail -q -n +2 {} + \
			| LC_ALL=C sort -r
	} > "${tmp_all_csv}"

	mv "${tmp_all_csv}" "${ALL_HISTORY_CSV_PATH}"
}

merge_all_history_csv

# 次回判定用のサイズを記録（git add 前に書き込むことで確実にpushされる）
echo "${SRC_SIZE_BYTES}" > "${PREV_SRC_SIZE_BYTE_TXT_PATH}"

cp -avf \
	"${ALL_HISTORY_CSV_PATH}" \
	"${GIT_REPO_DIR_PATH}"

cd "${GIT_REPO_DIR_PATH}"

# 1. 履歴を持たない一時ブランチへ切り替え
git checkout --orphan temp_clean_branch
git reset

# 2. 隠しファイル・隠しディレクトリを除いてステージング
git add --all -- ':!.*' ':!*/.*'

# コミット対象がなければ終了
if git diff --cached --quiet; then
  echo "コミット対象のファイル（隠しファイル除く）はありません。"
  git checkout -f master
  git branch -D temp_clean_branch
  exit 0
fi

# 3. 唯一のコミットを作成し、強制的に master ブランチへ上書きリネーム
git commit -m "${COMMIT_MSG}"
git branch -M master

# 4. 先にリモートリポジトリの master を1コミットで上書き（これで origin/master の参照先も最新に更新される）
git push -f -u origin master

# 5. 不要なリモート参照と操作履歴を期限切れにし、古いオブジェクトを完全に物理削除
git remote prune origin
git reflog expire --expire=now --all
git gc --prune=now

