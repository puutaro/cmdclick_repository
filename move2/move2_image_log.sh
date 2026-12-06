#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=ON
editExecute=ONCE
setVariableTypes="cond:CB=OR!AND"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=move2_image_log.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
filter1=
filter2=""
filter3=""
filter4=""
cond=OR
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

log_json_path="/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/log"
if echo "${HOME}" | grep -q vubabu; then
    log_json_path="/home/vubabu/デスクトップ/bigshare/娯楽/move/move2image/log"
fi

log_json_path="${log_json_path}/move2image.json"

if [ ! -f "${log_json_path}" ]; then
    echo "エラー: ログファイルが見つかりません -> ${log_json_path}" >&2
    exit 1
fi

# フィルタ条件の組み立て
conditions=()
for f in "${filter1:-}" "${filter2:-}" "${filter3:-}" "${filter4:-}"; do
    # 空欄はスキップ
    [ -z "$f" ] && continue

    # "=" が含まれていない不正な指定はスキップ
    if [[ "$f" != *"="* ]]; then
        continue
    fi

    # 最初の "=" でキーと値に分割
    key="${f%%=*}"
    val="${f#*=}"

    # "id=~," のように先頭に "~" がついている場合は取り除く
    val="${val#\~}"

    # 値が空の場合はスキップ
    [ -z "$val" ] && continue

    # jqで安全に使えるよう文字列をJSONエスケープ
    escaped_key=$(jq -Rn --arg k "$key" '$k')
    escaped_val=$(jq -Rn --arg v "$val" '$v')

    # 両方を小文字（ascii_downcase）に変換してから部分一致（contains）で判定
    conditions+=("((.[${escaped_key}] // \"\" | tostring | ascii_downcase) | contains(${escaped_val} | ascii_downcase))")
done

# AND / OR の結合演算子を決定（デフォルトは AND）
join_op="and"
case "${cond^^}" in
    "OR")
        join_op="or"
        ;;
    "AND"|"OR/AND"|"")
        join_op="and"
        ;;
esac

# jqのselectクエリを組み立て
if [ ${#conditions[@]} -eq 0 ]; then
    # 条件が1つも指定されていない場合は全件表示
    jq_filter='.log'
else
    # 条件配列を " and " または " or " で結合
    joined_cond="${conditions[0]}"
    for ((i=1; i<${#conditions[@]}; i++)); do
        joined_cond="${joined_cond} ${join_op} ${conditions[$i]}"
    done
    jq_filter=".log | map(select(${joined_cond}))"
fi

# 色付き（-C）で整形し、less（-Rで色維持）で閲覧
jq -C "${jq_filter}" "${log_json_path}" | less +G -R
