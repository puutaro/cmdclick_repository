#!/bin/bash

set -ue
SANITISED_COMMAND="${1}"
readonly SANITISED_COMMAND
echo "${SANITISED_COMMAND}"
# 3. cronに登録する設定行（毎日14時0分に実行）
CRON_JOB="0 14 * * * $SANITISED_COMMAND"

set +e
# 4. 現在のcron設定を取得し、重複がなければ新しく追加して保存（構文を修正して閉じ）
(crontab -l 2>/dev/null | grep -Fq "$SANITISED_COMMAND") && {
    echo "既に同じコマンドがcronに登録されています。"
} || {
    (crontab -l 2>/dev/null; echo "$CRON_JOB") | crontab -
    echo "cronの登録が完了しました！(毎日14:00に実行)"
}
yomel \
	--log \
	stage "show cron list" \
	-cmd "crontab" \
	--optList l
