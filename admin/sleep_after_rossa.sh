#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=sec:NUM=!1..100000!100
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=sleep_after_rossa.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
sec=11409
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# ループに入る前に開始時間を記録（エポック秒）
START_TIME=$(date +%s)

# figletコマンド（ASCIIアート生成ツール）が利用可能かチェック
HAS_FIGLET=false
if command -v figlet &> /dev/null; then
    HAS_FIGLET=true
fi

PREV_LINES=0

while :
do
    # 現在の経過時間を計算
    CURRENT_TIME=$(date +%s)
    ELAPSED=$((CURRENT_TIME - START_TIME))
    REMAIN=$((sec - ELAPSED))

    if [ ${REMAIN} -le 0 ]; then
        break
    fi

    # 前回の出力を上書きするためにカーソルを上へ移動してクリア
    if [ ${PREV_LINES} -gt 0 ]; then
        printf "\033[%dA\033[J" ${PREV_LINES}
    fi

    OUTPUT=""
	if [ "$HAS_FIGLET" = true ]; then
        # figletを使って巨大文字で残り秒数を表示（濃い青系）
        FIGLET_TEXT=$(figlet -w 100 -f standard "${REMAIN}s")
        OUTPUT="\033[1;34m${FIGLET_TEXT}\033[0m\n"
        OUTPUT+="\033[34m[SHUTDOWN WAITING] Elapsed: ${ELAPSED}s / ${sec}s\033[0m"
    else
        # figletがない場合のANSI装飾フォールバック
        # 外枠を濃い緑 (\033[32m または \033[1;32m)、中の文字を濃い青 (\033[34m)
        OUTPUT="\033[1;32m========================================\033[0m\n"
        OUTPUT+="\033[1;34m    >>>   SHUTDOWN IN: ${REMAIN} SECONDS   <<<\033[0m\n"
        OUTPUT+="\033[1;32m========================================\033[0m\n"
    fi
    # 出力と行数の更新
    echo -e "$OUTPUT"
    PREV_LINES=$(echo -e "$OUTPUT" | wc -l)

    sleep 1
done

echo ""
echo "end wait"
init 0
