#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="commit_tag:STXT="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=cc_repo_auto_commit.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetPrjPath="${HOME}/デスクトップ/share/shell/cmdclick"
commit_tag="[STAGE CHANGE]move2image integurate image and test imple"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

readonly first_arg="${1:-}"
case "${first_arg}" in
  "");;
  *)
    commit_tag="${first_arg}"
    ;;
esac

readonly SCRIPT_REAL_PATH=$(realpath "$0")
readonly MAX_BINARY_BYTES=3000000
readonly GIT_REP_URL="https://github.com/puutaro/cmdclick_repository.git"

is_binary_file() {
  local file_path="$1"
  if command -v file >/dev/null 2>&1; then
    local encoding
    encoding=$(file -b --mime-encoding "$file_path" 2>/dev/null || true)
    [ "$encoding" = "binary" ]
    return
  fi
  LC_ALL=C grep -q $'\x00' "$file_path"
}

get_file_size_bytes() {
  local file_path="$1"
  stat -c '%s' "$file_path" 2>/dev/null || wc -c <"$file_path"
}

get_latest_file_rel_path() {
  local line
  local size_bytes
  local rel_path

  while IFS= read -r line; do
    [ -z "$line" ] && continue
    rel_path="${line#* }"
    [ -f "$rel_path" ] || continue

    size_bytes=$(get_file_size_bytes "$rel_path")
    if [ "$size_bytes" -gt "$MAX_BINARY_BYTES" ] && is_binary_file "$rel_path"; then
      continue
    fi

    printf '%s\n' "$rel_path"
    return 0
  done < <(
    find . -path './.git' -prune -o -type f -printf '%T@ %p\n' 2>/dev/null \
      | sort -nr \
      | sed 's/^\S* \.\///'
  )

  return 1
}

stage_files_excluding_large_binaries() {
  local file_path
  local size_bytes
  local total_count=0
  local current_index=0

  git add -A

  # 対象ファイル数を事前に数えて進捗表示に使う
  while IFS= read -r -d '' file_path; do
    [ -z "$file_path" ] && continue
    total_count=$((total_count + 1))
  done < <(git diff --cached -z --name-only --diff-filter=ACMR)

  while IFS= read -r -d '' file_path; do
    [ -z "$file_path" ] && continue
    current_index=$((current_index + 1))

    printf '\r\033[Kチェック中 [%d/%d]: %s' "$current_index" "$total_count" "$file_path" >&2

    [ -f "$file_path" ] || continue

    size_bytes=$(get_file_size_bytes "$file_path")
    if [ "$size_bytes" -gt "$MAX_BINARY_BYTES" ] && is_binary_file "$file_path"; then
      printf '\r\033[K除外（3MB超バイナリ）: %s (%s bytes)\n' "$file_path" "$size_bytes" >&2
      git reset -q HEAD -- "$file_path"
    fi
  done < <(git diff --cached -z --name-only --diff-filter=ACMR)

  printf '\r\033[Kバイナリチェック完了 (%d件)\n' "$total_count" >&2
}
commit_latest_file_when_unstaged() {
  local latest_rel_path

  latest_rel_path=$(get_latest_file_rel_path || true)
  if [ -z "$latest_rel_path" ]; then
    echo "コミット対象となる最新ファイルが見つかりません。" >&2
    exit 1
  fi

  echo "変更がないため、最新ファイルパスでコミットします: $latest_rel_path"
  git commit --allow-empty -m "$latest_rel_path"
}

build_commit_message() {
  local statuses
  local action="update"
  local files
  local summary_files
  local total_files
  local shown_files
  local extra_count
  local path_summary
  local diff_stat
  local self_rel_path=""

  # リポジトリルート基準での自分自身の相対パスを取得
  local repo_root
  repo_root=$(git rev-parse --show-toplevel)
  if [[ "$SCRIPT_REAL_PATH" == "$repo_root/"* ]]; then
    self_rel_path="${SCRIPT_REAL_PATH#"$repo_root/"}"
  fi

  statuses=$(git diff --cached --name-status | awk '{print substr($1, 1, 1)}' | sort -u | tr -d '\n')
  case "$statuses" in
    A) action="add" ;;
    D) action="delete" ;;
    R) action="rename" ;;
    M) action="update" ;;
    *) action="update" ;;
  esac

  files=$(git diff --cached --name-only)

  # 自分自身を除外したリストを作成
  if [ -n "$self_rel_path" ]; then
    summary_files=$(printf '%s\n' "$files" | grep -vxF "$self_rel_path" || true)
  else
    summary_files="$files"
  fi

  # 自分自身「のみ」が変更された場合は自分自身を表示する（空になるのを防ぐ）
  if [ -z "$summary_files" ]; then
    summary_files="$files"
  fi

  total_files=$(printf '%s\n' "$summary_files" | grep -c .)
  shown_files=$(printf '%s\n' "$summary_files" | head -n 3 | paste -sd ', ' -)

  if [ "$total_files" -gt 3 ]; then
    extra_count=$((total_files - 3))
    path_summary="${shown_files} +${extra_count}"
  else
    path_summary="${shown_files}"
  fi

  diff_stat=$(git diff --cached --numstat | awk '
    $1 ~ /^[0-9]+$/ { add += $1 }
    $2 ~ /^[0-9]+$/ { del += $2 }
    END { printf "+%d/-%d", add + 0, del + 0 }
  ')
  case "${commit_tag}" in
    "")
      commit_tag=""
      ;;
    *)
      commit_tag="[${commit_tag}] "
      ;;
  esac
  printf '%s%s(%s): %s' "${commit_tag}" "$action" "$path_summary" "$diff_stat"
}

cd "${targetPrjPath}"

stage_files_excluding_large_binaries

if [ -z "$(git diff --cached --name-only)" ]; then
  echo "変更がないため、コミットおよびpushをスキップします。"
  exit 0
fi

# if [ -z "$(git diff --cached --name-only)" ]; then
#   commit_latest_file_when_unstaged
#   git push  origin master
#   exit 0
# fi

msg=$(build_commit_message)
echo "生成されたメッセージ: $msg"
git commit -m "$msg"
git push  origin master
