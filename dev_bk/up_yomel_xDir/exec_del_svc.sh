#!/bin/bash

set -ue

# 2. 登録時と同じ条件で改行やスペースを排除し、完全な1行にする
SANITISED_COMMAND="${1}"
readonly SANITISED_COMMAND

set +e
# 3. 現在のcron設定を取得し、該当のコマンドが含まれているか確認して削除
(crontab -l 2>/dev/null | grep -Fq "$SANITISED_COMMAND") && {
    # grep -v で一致しない行（＝削除したいジョブ以外の行）だけを残して上書き保存
    (crontab -l 2>/dev/null | grep -Fv "$SANITISED_COMMAND") | crontab -
    echo "cronの削除が完了しました！(毎日14:00の実行を停止しました)"
} || {
    echo "指定されたコマンドはcronに登録されていませんでした。"
}

yomel \
	--log \
	stage "show cron list" \
	-cmd "crontab" \
	--optList l