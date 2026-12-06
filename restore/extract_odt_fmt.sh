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
scriptFileName=extract_odt_fmt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetDir=/media/xbabu/video/ups_bk/bk
outDir=/home/xbabu/デスクトップ/rshare/restore_work/outodt_fmt_by_ups
stampDirName=ups_odt_stamp
saveDirName=ups_odt_save
extends=odt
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
readonly progressDir="${scriptDir}/extract_odt_fmtDir/progress"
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

echo "scan and sort total files.."
# -print0 と sort -z でヌル文字区切りのままファイル順序を完全に固定
mapfile -d '' odt_files < <(find "${targetDir}" -type f -print0 | sort -z)
total_files=${#odt_files[@]}

if [ "${total_files}" -eq 0 ]; then
    echo "総数: 0"
    exit 0
fi

# stampDir にある「1から連続する最大の連番」を高速に取得
max_seq=$(find "${stampDir}" -maxdepth 1 -type f -printf "%f\n" \
    | sed -n 's/^\([0-9]\+\)\.txt$/\1/p' \
    | sort -n \
    | awk 'BEGIN{prev=0} $1 == prev + 1 {prev=$1} $1 > prev + 1 {exit} END{print prev}')

# 再開インデックスの計算（最大連番 - 20、最小値は1）
start_idx=$((max_seq - 20))
if [ "${start_idx}" -lt 1 ]; then
    start_idx=1
fi
# start_idx 以上の stamp と save ファイルを削除して状態をクリーンにする
for dir in "${stampDir}" "${saveDir}"; do
    find "${dir}" -maxdepth 1 -type f -printf "%f\n" | while IFS= read -r fname; do
        if [[ "${fname}" =~ ^([0-9]+)\.txt$ ]]; then
            num="${BASH_REMATCH[1]}"
            if [ "${num}" -ge "${start_idx}" ]; then
                rm -f "${dir}/${fname}"
            fi
        fi
    done
done

echo "並列数: ${maxProcNum} / 連続完了数: ${max_seq} / 再開位置: ${start_idx}番目から"

# 進捗表示用の共通関数
print_progress() {
    local current_done current_hit percent
    current_done=$(find "${stampDir}" -maxdepth 1 -type f | wc -l)
    current_hit=$(find "${saveDir}" -maxdepth 1 -type f | wc -l)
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

# 配列のインデックス(0始まり)に合わせてループを start_idx から開始
for (( i = start_idx - 1; i < total_files; i++ ))
do
    odt_path="${odt_files[$i]}"
    current_idx=$((i + 1))

    # 同時実行数が maxProcNum に達していれば、1つ終わるまで待機
    while [ "$(jobs -rp | wc -l)" -ge "${maxProcNum}" ]; do
        sleep 0.05
    done

    # 各ファイルをバックグラウンドで並列処理
    (
        idx="${current_idx}"
        is_odt=0
        mime_type=$(file -b --mime-type "$odt_path" 2>/dev/null)

        case "$mime_type" in
            application/vnd.oasis.opendocument.text)
                is_odt=1
                ;;
            application/zip)
                if unzip -p "$odt_path" mimetype 2>/dev/null | grep -q "^application/vnd.oasis.opendocument.text$"; then
                    is_odt=1
                fi
                ;;
        esac

        if [ "${is_odt}" -eq 1 ]; then
            base_name=$(basename "${odt_path}")
            dest_name=$(printf "%06d_%s" "${idx}" "${base_name}")
            cp -pf "${odt_path}" "${outDir}/${dest_name}"
            touch "${saveDir}/${idx}.txt"
        fi

        # 処理完了スタンプを作成
        touch "${stampDir}/${idx}.txt"
    ) &
done

# すべての並列ジョブが完了するのを待機
wait

# 監視プロセスを停止し、最終的な100%の状態を確定表示
cleanup
monitor_pid=""
print_progress
echo ""

final_hit=$(find "${saveDir}" -maxdepth 1 -type f | wc -l)
echo "総数: ${final_hit}"
