#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=targetDir:STXT=
setVariableTypes=outDir:STXT=
setVariableTypes=stampDirName:STXT=
setVariableTypes=saveDirName:STXT=
setVariableTypes=maxProcNum:NUM=!1..10000!1
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=extract_xcf_fmt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetDir=/home/xbabu/mnt/ups_bk/bk
outDir=/home/xbabu/デスクトップ/rshare/restore_work/outxcf_fmt_by_ups
stampDirName=ups_xcf_stamp
saveDirName=ups_xcf_save
extends=xcf
maxProcNum=12
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly logPath="/home/xbabu/デスクトップ/rshare/temp/agg.txt"

if [ ! -d "${targetDir}" ]; then
    echo "targetDir not found: ${targetDir}"
    exit 1
fi
if [ ! -d "${outDir}" ]; then
    echo "outDir not found: ${outDir}"
    exit 1
fi

# maxProcNum のバリデーション（1以上の整数でない場合はデフォルト値 4 を使用）
if ! [[ "${maxProcNum}" =~ ^[1-9][0-9]*$ ]]; then
    maxProcNum=4
fi

# スクリプト自身のディレクトリを基準にスタンプ用ディレクトリを準備
readonly scriptDir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly progressDir="${scriptDir}/extract_xcf_fmtDir/progress"
readonly stampDir="${progressDir}/stamp/${stampDirName}"
readonly saveDir="${progressDir}/save/${saveDirName}"

# 再開できるように削除(rm -rf)はせず、ディレクトリが存在しなければ作成
mkdir -p "${stampDir}" "${saveDir}"

# 終了時・中断時に監視プロセスを確実に停止するクリーンアップ処理
monitor_pid=""
cleanup() {
    if [ -n "${monitor_pid}" ] && kill -0 "${monitor_pid}" 2>/dev/null; then
        kill "${monitor_pid}" 2>/dev/null
        wait "${monitor_pid}" 2>/dev/null
    fi
}
trap cleanup EXIT INT TERM

# ファイルが GIMP XCF フォーマットか判定する関数（高速化版）
is_gimp_xcf() {
    local filepath="$1"
    local file_info

    [ -r "$filepath" ] && [ -s "$filepath" ] || return 1

    # XCF ファイルの先頭9バイトは "gimp xcf "（バイナリを変数に入れない）
    if LC_ALL=C head -c 9 "$filepath" 2>/dev/null | LC_ALL=C grep -q '^gimp xcf $'; then
        return 0
    fi

    # マジックバイト不一致時のみ file コマンドで確認
    file_info=$(file -b --mime-type "$filepath" 2>/dev/null)
    if [ "$file_info" = "image/x-xcf" ]; then
        return 0
    fi

    file_info=$(file -b "$filepath" 2>/dev/null)
    if [[ "$file_info" == *"GIMP XCF"* || "$file_info" == *"gimp xcf"* ]]; then
        return 0
    fi

    return 1
}

export outDir stampDir saveDir

export outDir stampDir saveDir

echo "scan and sort total files.."
# -print0 と sort -z でヌル文字区切りのままファイル順序を完全に固定
mapfile -d '' target_files < <(find "${targetDir}" -type f -print0 | sort -z)
total_files=${#target_files[@]}

if [ "${total_files}" -eq 0 ]; then
    echo "総数: 0"
    exit 0
fi

# stampDir にある「1から連続する最大の連番」を高速に取得
max_seq=$(find "${stampDir}" -maxdepth 1 -type f -printf "%f\n" \
    | sed -n 's/^\([0-9]\+\)\.txt$/\1/p' \
    | sort -n \
    | awk 'BEGIN{prev=0} $1 == prev + 1 {prev=$1} $1 > prev + 1 {exit} END{print prev}')
max_seq=${max_seq:-0}

# 再開インデックスの計算（最大連番 - 20、最小値は1）
start_idx=$((max_seq - 20))
if [ "${start_idx}" -lt 1 ]; then
    start_idx=1
fi

# start_idx 以上の stamp と save ファイルをまとめて削除して状態をクリーンにする
for dir in "${stampDir}" "${saveDir}"; do
    find "${dir}" -maxdepth 1 -type f -printf "%f\n" \
        | awk -v s="${start_idx}" '/^[0-9]+\.txt$/ { n=$0; sub(/\.txt$/, "", n); if (n+0 >= s) print $0 }' \
        | xargs -r -I{} rm -f "${dir}/{}"
done

echo "並列数: ${maxProcNum} / 連続完了数: ${max_seq} / 再開位置: ${start_idx}番目から"

# 進捗表示用の共通関数
print_progress() {
    local current_done current_hit percent
    current_done=$(find "${stampDir}" -maxdepth 1 -type f -printf '.' | wc -c)
    current_hit=$(find "${saveDir}" -maxdepth 1 -type f -printf '.' | wc -c)
    percent=$((current_done * 100 / total_files))
    printf "\r%d%% %d/%d targetExtend:%s hit:%d " "$percent" "$current_done" "$total_files" "$extends" "$current_hit"
}

# バックグラウンドで5秒ごとにスタンプファイル数を集計して表示
(
    while true; do
        print_progress
        sleep 5
    done
) &
monitor_pid=$!

# 1件あたりの処理関数（xargs -P から呼び出し）

# インデックスとファイルパスを NUL 区切りで生成し、xargs -P で並列実行
{
    for (( i = start_idx - 1; i < total_files; i++ )); do
        printf "%d\0%s\0" "$((i + 1))" "${target_files[$i]}"
    done
} | xargs -0 -n 2 -P "${maxProcNum}" bash -c '
is_gimp_xcf() {
    local filepath="$1"
    local file_info

    [ -r "$filepath" ] && [ -s "$filepath" ] || return 1

    if LC_ALL=C head -c 9 "$filepath" 2>/dev/null | LC_ALL=C grep -q "^gimp xcf $"; then
        return 0
    fi

    file_info=$(file -b --mime-type "$filepath" 2>/dev/null)
    if [ "$file_info" = "image/x-xcf" ]; then
        return 0
    fi

    file_info=$(file -b "$filepath" 2>/dev/null)
    if [[ "$file_info" == *"GIMP XCF"* || "$file_info" == *"gimp xcf"* ]]; then
        return 0
    fi

    return 1
}

idx="$1"
file_path="$2"

if is_gimp_xcf "${file_path}"; then
    base_name="${file_path##*/}"
    printf -v dest_name "%06d_%s" "${idx}" "${base_name}"
    cp -pf "${file_path}" "${outDir}/${dest_name}"
    : > "${saveDir}/${idx}.txt"
fi

: > "${stampDir}/${idx}.txt"
' _

# 監視プロセスを停止し、最終的な100%の状態を確定表示
cleanup
monitor_pid=""
print_progress
echo ""

final_hit=$(find "${saveDir}" -maxdepth 1 -type f -printf '.' | wc -c)
echo "総数: ${final_hit}"
