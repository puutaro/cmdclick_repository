#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="onHIraSearch:CB=ON!OFF"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=gz_extract.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
SRC_DIR=/home/xbabu/デスクトップ/rshare/rossa_restore/restoregz
TEMP_DIR=/home/xbabu/デスクトップ/rshare/restore_work/temp
OUT_DIR=/home/xbabu/デスクトップ/rshare/restore_work/out
SEARCH_EXTEND="odt"
# SEARCH_EXTEND="odt|xml"
onHIraSearch=OFF
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

mkdir -p "$TEMP_DIR" "$OUT_DIR"

# 1. 事前に全.gzファイルを配列に読み込み、総数をカウント
mapfile -d '' gz_files < <(find "$SRC_DIR" -type f -name "*.gz" -print0)
total_files=${#gz_files[@]}

if [ "$total_files" -eq 0 ]; then
    echo "対象の .gz ファイルが見つかりませんでした: $SRC_DIR"
    exit 0
fi

echo "検索開始: 全 ${total_files} ファイル (対象形式: ${SEARCH_EXTEND} / ひらがな検索: ${onHIraSearch})"
echo "----------------------------------------"

current_idx=0
hit_count=0

# 2. 配列をループして1ファイルずつ処理
for gz_file in "${gz_files[@]}"; do
    ((current_idx++))
    
    # パーセンテージ（整数）を計算
    percent=$((current_idx * 100 / total_files))

    # 定位置表示用の文字列を作成（ターミナル幅を超えた折り返しによる表示崩れを防止）
    cols=$(tput cols 2>/dev/null || echo 80)
    status_line="${percent}% [${current_idx}/${total_files}] ヒット数:${hit_count}件 ${gz_file}"
    max_len=$((cols - 15))
    if [ "$max_len" -gt 10 ] && [ "${#status_line}" -gt "$max_len" ]; then
        status_line="${status_line:0:$max_len}..."
    fi
    printf "\r\033[K%s" "$status_line"

    # 作業用ディレクトリを空にする
    rm -rf "${TEMP_DIR:?}"/*

    base_name=$(basename "$gz_file" .gz)
    extracted_file="$TEMP_DIR/$base_name"

    # 1. gzを解凍（壊れたgzファイルはスキップ）
    if ! gunzip -c "$gz_file" > "$extracted_file" 2>/dev/null; then
        continue
    fi

    # 2. 解凍後のファイルの中身（MIMEタイプ）から形式を判定
    mime_type=$(file -b --mime-type "$extracted_file" 2>/dev/null)
    detected_ext=""

    case "$mime_type" in
        application/vnd.oasis.opendocument.text)
            detected_ext="odt"
            ;;
        text/xml|application/xml)
            detected_ext="xml"
            ;;
        application/zip)
            # 念のため通常のzipとして認識された場合も、中身にcontent.xmlがあればodtとみなす
            if unzip -l "$extracted_file" 2>/dev/null | grep -q "content.xml"; then
                detected_ext="odt"
            fi
            ;;
    esac

    # 判定された形式が SEARCH_EXTEND (odt|xml) に一致しなければスキップ
    if [ -z "$detected_ext" ] || ! echo "$detected_ext" | grep -qiE "^(${SEARCH_EXTEND})$"; then
        continue
    fi

    # 3. onHIraSearch が ON の場合のみ、中身にひらがなが含まれるかチェック
    if [ "${onHIraSearch^^}" = "ON" ]; then
        if [ "$detected_ext" = "odt" ]; then
            if ! unzip -p "$extracted_file" 2>/dev/null | rg -q '[ぁ-ん]'; then
                continue
            fi
        else
            if ! rg -zq '[ぁ-ん]' "$extracted_file" 2>/dev/null; then
                continue
            fi
        fi
    fi

    # 4. 保存処理（ONならひらがなあり、OFFなら無条件で保存）
    ((hit_count++))

    # 元のファイル名に既に拡張子がついていなければ、判定した拡張子を付与
    if echo "$base_name" | grep -qiE "\.${detected_ext}$"; then
        out_name="$base_name"
    else
        out_name="${base_name}.${detected_ext}"
    fi

    dest_path="$OUT_DIR/${out_name}"
    cp -f "$extracted_file" "$dest_path"
    
    # 保存先パスを改行付きで出力
    printf "\r\033[K[HIT] %s\n" "${dest_path}"
done

# 最後に進捗行をクリアして完了メッセージを表示
rm -rf "${TEMP_DIR:?}"/*
printf "\r\033[K----------------------------------------\n"
echo "完了しました (合計ヒット数: ${hit_count}件): $OUT_DIR"
