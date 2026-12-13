#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="MODE:CB=SUSPEND!SHUTDOWN"
setVariableTypes="MAX_MINUTES:NUM=!1..100000!60"
setVariableTypes="INTERVAL_SECONDS:NUM=!1..1000!10"
setVariableTypes="MAX_CPU_USAGE:NUM=!1..100!1"
setVariableTypes="REQUIRED_COUNT:NUM=!1..100!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=sleep_monitor_haumi.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
MODE=SHUTDOWN
# 監視インターバル（秒）: 1分ごと
INTERVAL_SECONDS=60
# 必要な連続回数: 12回（12分間連続で条件を満たしたらスリープ）
REQUIRED_COUNT=15
# CPU使用率の閾値（%以下）
MAX_CPU_USAGE=7
# 死活監視する対象IPアドレス（pingが通らないことが条件。空欄ならスキップ）
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# --- 設定項目 ---
readonly CUR_DIR_PATH=$(dirname "${0}")
readonly SLEEP_MONITOR_DIR="${CUR_DIR_PATH}/sleep_monitorDir"
readonly PING_IP_ADDRESS="$(cat "${SLEEP_MONITOR_DIR}/piar_ping.txt")"
# ----------------

set -ue


readonly first_arg="${1:-}"
case "${first_arg}" in
    "");;
    *)
        MODE="${first_arg}"
        ;;
esac
kill_previous_same_script() {
    local self_pid="$$"
    local parent_pid="$PPID"
    local target_name
    local pid
    local cmd

    target_name="$(basename "$0")"

    while read -r pid cmd; do
        [ -z "$pid" ] && continue
        if [ "$pid" != "$self_pid" ] && [ "$pid" != "$parent_pid" ]; then
            case "$cmd" in
                *"/$target_name"*|*" $target_name"*|"$target_name"*)
                    kill "$pid" 2>/dev/null || true
                    ;;
            esac
        fi
    done < <(ps -eo pid=,args=)
}

# 呼び出し
kill_previous_same_script

# X11のディスプレイを明示（xprintidleが動作するようにする）
export DISPLAY=:0

INTERVAL_MS=$((INTERVAL_SECONDS * 1000))
consecutive_count=0

# 実行アクション用関数（ループより上で定義）
exec_act(){
    # ${MODE^^} を使うことで、小文字(suspend)で渡されても大文字に変換して安全に判定できます
    case "${MODE^^}" in
        SHUTDOWN)
            echo "シャットダウンを実行します..."
            systemctl poweroff
            ;;
        *)
            echo "サスペンドを実行します..."
            systemctl suspend
            ;;
    esac
}

echo "=== Linux用 自動電源管理監視を開始 ==="
echo "モード: ${MODE}"
echo "条件: 入力なし ＆ CPU使用率 <= ${MAX_CPU_USAGE}% ＆ ping(${PING_IP_ADDRESS})不通 が ${REQUIRED_COUNT}回連続"

while true; do
    # 1. CPU使用率の取得
    idle_cpu=$(vmstat 1 2 | tail -1 | awk '{print $15}')
    if ! [[ "$idle_cpu" =~ ^[0-9]+$ ]]; then
        idle_cpu=100
    fi
    cpu_usage=$((100 - idle_cpu))

    # 2. 最終操作からの経過時間（ミリ秒）を xprintidle から取得
    current_idle=$(xprintidle 2>/dev/null || echo 0)
    if ! [[ "$current_idle" =~ ^[0-9]+$ ]]; then
        current_idle=0
    fi

    # 3. 入力判定
    input_exists=true
    if [ "$current_idle" -ge "$INTERVAL_MS" ]; then
        input_exists=false
    fi

    # 4. ping 判定（通らない場合に ping_unreachable=true）
    ping_unreachable=true
    ping_status="SKIP"
    if [ -n "$PING_IP_ADDRESS" ]; then
        if ping -c 1 -W 2 "$PING_IP_ADDRESS" >/dev/null 2>&1; then
            ping_unreachable=false
            ping_status="REACHABLE"
        else
            ping_unreachable=true
            ping_status="UNREACHABLE"
        fi
    fi

    # 5. 条件判定: 「inputがない」かつ「CPU使用率が指定値以下」かつ「pingが通らない」
    if [ "$input_exists" = false ] && [ "$cpu_usage" -le "$MAX_CPU_USAGE" ] && [ "$ping_unreachable" = true ]; then
        consecutive_count=$((consecutive_count + 1))
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] 条件一致: CPU=${cpu_usage}%, 無操作時間=$((current_idle / 1000))秒, ping(${PING_IP_ADDRESS})=${ping_status} (連続カウント: $consecutive_count/$REQUIRED_COUNT)"
        
        # 指定回数連続したらアクション実行
        if [ "$consecutive_count" -ge "$REQUIRED_COUNT" ]; then
            echo "条件を ${REQUIRED_COUNT}回連続で満たしました。${MODE} に移行します。"
            exec_act
            
            # スリープ復帰直後の誤動作を防ぐため、カウンターをリセットして少し待機
            consecutive_count=0
            sleep 120
        fi
    else
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] 条件不一致: CPU=${cpu_usage}%, 無操作時間=$((current_idle / 1000))秒, ping(${PING_IP_ADDRESS})=${ping_status} (リセット)"
        consecutive_count=0
    fi

    sleep "$INTERVAL_SECONDS"
done
