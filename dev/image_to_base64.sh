#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=image_to_base64.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
imagePath=/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/webdi/image/dog_irast_zoom2.webp
prefix="url("
# suffix=") no-repeat center / cover"
suffix=") no-repeat right bottom / contain"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# 引数チェック
if [ -z "$imagePath" ] || [ ! -f "$imagePath" ]; then
    echo "エラー: 有効な画像ファイルを指定してください。" >&2
    echo "使い方: $0 <画像ファイル>" >&2
    exit 1
fi

FILE="$imagePath"
# 拡張子を小文字にして取得
EXT="${FILE##*.}"
EXT_LOWER=$(echo "$EXT" | tr '[:upper:]' '[:lower:]')

# 拡張子に応じたMIMEタイプの判定
case "$EXT_LOWER" in
    png)
        MIME="image/png"
        ;;
    jpg|jpeg)
        MIME="image/jpeg"
        ;;
    webp)
        MIME="image/webp"
        ;;
    *)
        echo "エラー: 対応していない拡張子です (png, jpeg, jpg, webp のみ対応)" >&2
        exit 1
        ;;
esac

# OS判定（Linuxのbase64は改行抑止に -w 0 が必要、macOSは不要）
if [[ "$OSTYPE" == "darwin"* ]]; then
    BASE64_STR=$(base64 < "$FILE")
else
    BASE64_STR=$(base64 -w 0 "$FILE")
fi

# HTMLのimgタグ形式で出力
echo "${prefix}data:${MIME};base64,${BASE64_STR}${suffix}"
