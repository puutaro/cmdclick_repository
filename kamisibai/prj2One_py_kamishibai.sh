#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="targetPrj:STXT="
setVariableTypes="excludeExtend:STXT="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=prj2One_py_kamishibai.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
desc="movie to kamisibai"
targetPrj=/home/xbabu/デスクトップ/share/shell/cmdclick/kamisibai/kamisibaiDir2/image_capture
excludeExtend="zoom.html|share/openZoomLink.js|share/layoutToolbarRowsByCount.js|txtScale|imgScale|search.html|search.js|searchCss.css| aa"
includeDir=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ueo pipefail

cd "${targetPrj}"
EXCLUDES="
.git
.difbk
.difbk_ignore
.gitignore
frontend/node_modules
LICENCE
"
EXCLUDES="$(
    echo "${EXCLUDES}" \
    | aku trm -p "#" \
)"
echo_home_desktop(){
    local desctop=""
    for dir in "$HOME/Desktop" "$HOME/デスクトップ"; 
    do
        # ディレクトリが存在する場合のみ処理
        if [ ! -d "$dir" ]; then
            continue
        fi
        # 配下のファイル数をカウント（サブディレクトリ含む・隠しファイル除外）
        count=$(find "$dir" -maxdepth 2 -mindepth 2 -type d | wc -l)
        if [ "$count" -ge 4 ]; then
            desctop="$dir"
            break
        fi
    done
    echo "${desctop}"
}
# 出力ファイル名
readonly OUTPUT_FILE="$(echo_home_desktop)/share/temp/prjAllText/project.txt"

exclude_path(){
    local exclueds_arg="${1}"
    awk \
        -v exclueds_arg="${exclueds_arg}" \
        'BEGIN{
            exclude_array_len = split(exclueds_arg, exclude_array, "\n");
            for (i=1; i<=exclude_array_len; i++){
                exclude = exclude_array[i]
                exclude_array[i] = "^"exclude"(/|$)"
            }
        }
        {
            for (i=1; i<=exclude_array_len; i++){
                exclude = exclude_array[i]
                if($0 ~ exclude) {
                    next
                }
            }
            print $0
    }'
}
exclude_extend(){
    local exclueds_arg="${1}"
    awk \
        -v exclueds_arg="${exclueds_arg}" \
        'BEGIN{
            exclude_array_len = split(exclueds_arg, exclude_array, "\n");
            for (i=1; i<=exclude_array_len; i++){
                exclude = exclude_array[i]
                exclude_array[i] = "."exclude"$"
            }
        }
        {
            for (i=1; i<=exclude_array_len; i++){
                exclude = exclude_array[i]
                if($0 ~ exclude) {
                    next
                }
            }
            print $0
    }'
}
# 出力ファイルを初期化（既存のものを空にする）
output=$(
    printf '##### %s\n\n' "${desc}"
)

extraExcludes=$(
echo "
make_image_capture_anime_whisper.py
make_image_capture_aniwhis_no_merge.py
make_image_capture_kotoba.py
make_image_capture_qwen.py
make_image_capture_whisper_copy.py
make_image_capture_whisper_first.py
make_image_capture.py
" \
    | aku trm \
    | tr '\n' '|' \
    | sed 's/|$//'
)
# 処理対象外にするバイナリの拡張子（必要に応じて追加してください）
# go.sum や画像、実行ファイルなどを除外対象にしています
IGNORE_EXTENSIONS="exe|png|jpg|jpeg|gif|ico|zip|tar.gz|pdf|pyc|sublime-project|sublime-workspace"
IGNORE_EXTENSIONS=$(\
    yomel \
    /// "concat extensions" \
    // "pass igonre extensions" \
    -c echo \
    -a "${IGNORE_EXTENSIONS}"\
    // "exec concat" \
    -c awk \
    -oVar v \
    -vValue --n "excludeExtend=\"${excludeExtend}|${extraExcludes}\"" \
    -aBody --s '{
        if(!excludeExtend) {
            print $0
            next
        }
        printf ("%s|%s\n", $0, excludeExtend)
    }'
)
IGNORE_EXTENSIONS="$(\
    echo "${IGNORE_EXTENSIONS}"\
    | sed 's/|/\n/' \
)"

echo "ファイルを結合中..."
# findコマンドの条件：
# 1. `.` で始まる隠しファイルや隠しディレクトリ（.git, .vscodeなど）を除外
# 2. 通常のファイルのみを対象
# 3. 指定したバイナリ拡張子を除外
readonly DISPLAY_LABEL="@@@@@@"
readonly file_con=$(
    find "${targetPrj}" -type f \
    | sed "s|${targetPrj}/||" \
    | exclude_path "${EXCLUDES}" \
    | exclude_extend "${IGNORE_EXTENSIONS}" \
)
readonly file_con_num="$(echo "${file_con}" | wc -l)"
readonly FILE_PATH_LABEL="### file path"
echo "${file_con}" \
    | awk \
        -v targetPrj="${targetPrj}" \
        -v self_name="$(basename "$0")" \
        -v output_file="${OUTPUT_FILE}" \
        -v DISPLAY_LABEL="${DISPLAY_LABEL}" \
        -v FILE_PATH_LABEL="${FILE_PATH_LABEL}" \
        '
        BEGIN {
            # 出力全体のバッファ
            all_content = ""
        }
        {
            file = $0

            # 1. 自身（このスクリプト）と出力ファイルはスキップ
            # （basename を抽出）
            n = split(file, parts, "/")
            bname = parts[n]
            if (bname == self_name || file == output_file) {
                next
            }
            print "file \"" file "\" | grep -qE \x27text|empty\x27 && { printf \x27\\n\\n"FILE_PATH_LABEL" [ "file" ]\\n\x27 \"" file "\"; cat \"" file "\"; echo \x22\x22; } ; echo \x22"DISPLAY_LABEL" " file "\x22"
        }
    '\
| bash \
| tee >(grep -v "^${DISPLAY_LABEL}" > "${OUTPUT_FILE}") \
| awk \
    -v file_con_num="${file_con_num}" \
    -v FILE_PATH_LABEL="^${FILE_PATH_LABEL}" \
'
BEGIN {
    file_con_num = file_con_num + 0
    file_count = 0
}
{
    if($0 ~ FILE_PATH_LABEL && index($0, "%s") == 0) {
        file_count++
    } 
    if($0 !~ /^'${DISPLAY_LABEL}'/) next
    gsub(/^'${DISPLAY_LABEL}' /, "", $0)
    percentage = int((file_count * 100) / file_con_num )

    p = (percentage < 0) ? 0 : (percentage > 100 ? 100 : percentage)
        
    # --- 色の計算ロジック (緑 -> 濃い青へ移行) ---
    # 0%のとき: 緑が強く、青がない状態 (R=0, G=5, B=0 -> カラーコード: 46)
    # 100%のとき: 緑が消えて、深い青になる (R=0, G=0, B=5 -> カラーコード: 21)
    
    r = 0
    # 進捗が進むにつれて緑(g)を減らす (5 -> 0)
    g = int(5 - (p * 5 / 100))
    # 進捗が進むにつれて青(b)を増やす (0 -> 5)
    b = int(p * 5 / 100)
    
    # 256色カラーコードを計算 (16 + 36*R + 6*G + B)
    color_code = 16 + (36 * r) + (6 * g) + b
    
    format_string = sprintf("\033[38;5;%dm[%%03d%%] %%s \033[0m\n", color_code)
    printf(format_string, percentage, $0)

   # printf ("\033[32m[%03d%] %s \033[0m\n", percentage, $0)
}' \
|| e=$?

echo "結合が完了しました！"
echo "出力ファイル: $OUTPUT_FILE"
echo -n "${OUTPUT_FILE}" | xclip -selection c
