#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=ON
editExecute=ONCE
setVariableTypes="PARENT_DIR:STXT="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=odtSelector.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
PARENT_DIR=/home/xbabu/デスクトップ/rshare/作品復元/src2
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

export SHELL=/bin/bash
export PARENT_DIR="${PARENT_DIR}"
export TARGET_DIR="${PARENT_DIR}/data"
export DELETE_DIR="$PARENT_DIR/delete"
export SAVE_DIR="$PARENT_DIR/save"
export ESCAPE_DIR="$PARENT_DIR/escape"
export SEARCH_DIR="$PARENT_DIR/atode"
export HISTORY_FILE=$(mktemp)

# スクリプト終了時に一時履歴ファイルを削除
trap 'rm -f "$HISTORY_FILE"' EXIT

mkdir -p "$DELETE_DIR" "$SAVE_DIR" "$ESCAPE_DIR" "$SEARCH_DIR"
cd "$TARGET_DIR" || exit 1

# ファイル一覧取得関数
list_files() {
    find . \
        -maxdepth 1 \
        -type f \
        -name '*.odt' \
        -printf '%f\n' \
    | sort
}
export -f list_files

# プレビュー関数（通常は odt2txt、壊れている場合は content.xml にフォールバック）
preview_odt() {
    local target="$1"
    [ -z "$target" ] && return 0

    local out
    out=$(odt2txt "$target" 2>&1)
    local rc=$?

    # odt2txt が正常終了し、空でなければそのまま表示
    if [ "$rc" -eq 0 ] && [ -n "$out" ]; then
        printf '%s\n' "$out"
        return 0
    fi

    # 壊れている場合：ZIP内から content.xml の抽出を試みる
    local xml
    xml=$(unzip -p "$target" "content.xml" 2>/dev/null)

    if [ -n "$xml" ]; then
        {
            echo "⚠️ [ODT破損のため content.xml を表示中: $target]"
            if [ -n "$out" ]; then
                echo "--- odt2txt エラー: $out ---"
            fi
            echo ""
            # 読みやすいよう XML タグを除去して整形（生XMLを見たい場合は下の2行をコメントアウトして `printf '%s\n' "$xml"` に変更）
            printf '%s' "$xml" | sed -e 's/<[^>]*>/ /g' -e 's/[[:space:]]\+/ /g' -e 's/ *。/。\n/g'
        }
        return 0
    fi

    # content.xml すら抜けない場合はエラー内容と先頭バイト情報を表示
    {
        echo "❌ [ODT/ZIP 破損のため読み込み不可: $target]"
        [ -n "$out" ] && printf 'odt2txt: %s\n' "$out"
        unzip -t "$target" 2>&1 || true
    }
}
export -f preview_odt

# 汎用移動関数（履歴に「移動前パス<TAB>移動後パス」を記録）
move_with_history() {
    local src_file="$1"
    local dest_dir="$2"
    local src_path="$TARGET_DIR/$src_file"
    local dest_path="$dest_dir/$src_file"

    if [ -f "$src_path" ]; then
        mv -f "$src_path" "$dest_path"
        printf '%s\t%s\n' "$src_path" "$dest_path" >> "$HISTORY_FILE"
    fi
}
export -f move_with_history

# Alt+s 用の保存＆リネーム関数（履歴記録対応）
save_with_rename() {
    local src_file="$1"
    local new_name

    while :; do
        new_name=$(
            webdi form \
                --title="ファイルの保存" \
                --text="保存するファイル名を入力してください（.odtは自動付与されます）" \
                --field "new file name" "${src_file%.odt}" \
                --id "odt_preview" \
                --font-size 30 \
                --borders 10
        )
        # キャンセルされた、または空欄の場合は関数を抜ける
        [ -z "$new_name" ] && return 0

        # webdi/yad特有の末尾「|」があれば除去
        new_name="${new_name%|}"

        # 元のファイル名と違う名前が入力されたらループを抜ける
        if [ "${src_file%.odt}" != "${new_name%.odt}" ]; then
            break
        fi
    done

    new_name="${new_name/%.odt/}"
    # 8桁のランダム英数字を生成
    local rand=$(tr -dc 'a-zA-Z0-9' < /dev/urandom | head -c 8)
    # 新しいファイル名を組み立ててリネーム
    new_name="${new_name}_${rand}.odt"

    local src_path="$TARGET_DIR/$src_file"
    local dest_path="$SAVE_DIR/$new_name"

    if [ -f "$src_path" ]; then
        mv -f "$src_path" "$dest_path"
        printf '%s\t%s\n' "$src_path" "$dest_path" >> "$HISTORY_FILE"
        notify-send -t 2000 "ODT仕分け" "保存しました: $new_name"
    fi
}
export -f save_with_rename

# Alt+r 用の直前操作取消（Undo）関数
undo_latest() {
    [ ! -s "$HISTORY_FILE" ] && return 0

    local last_line
    last_line=$(tail -n 1 "$HISTORY_FILE")
    sed -i '$d' "$HISTORY_FILE"

    local src_path="${last_line%%$'\t'*}"
    local dest_path="${last_line#*$'\t'}"

    if [ -f "$dest_path" ]; then
        mv -f "$dest_path" "$src_path"
        notify-send -t 1500 "ODT仕分け" "元に戻しました: $(basename "$src_path")"
    fi
}
export -f undo_latest

HEADER_BASE="[Alt+d] 削除 | [Alt+s] 保存 | [Alt+e] escape保存 | [Alt+a] search保存 | [Alt+r] 取消 | [PgUp/PgDn] プレビュースクロール | [Esc] 終了"

# fzf起動
list_files | fzf \
    --cycle \
    --preview "preview_odt {}" \
    --preview-window="right:70%:wrap" \
    --header="$HEADER_BASE" \
    --bind "pgdn:preview-page-down" \
    --bind "pgup:preview-page-up" \
    --bind "alt-d:execute-silent(move_with_history {} \"$DELETE_DIR\")+reload(list_files)+change-header($HEADER_BASE"$'\n'"🗑️ delete へ移動しました)" \
    --bind "alt-s:execute(save_with_rename {})+reload(list_files)+change-header($HEADER_BASE"$'\n'"💾 save に保存しました)" \
    --bind "alt-e:execute-silent(move_with_history {} \"$ESCAPE_DIR\")+reload(list_files)+change-header($HEADER_BASE"$'\n'"📦 escape へ移動しました)" \
    --bind "alt-a:execute-silent(move_with_history {} \"$SEARCH_DIR\")+reload(list_files)+change-header($HEADER_BASE"$'\n'"🔍 atode へ移動しました)" \
    --bind "alt-r:execute-silent(undo_latest)+reload(list_files)+change-header($HEADER_BASE"$'\n'"↩️ 直前の操作を取り消しました)"