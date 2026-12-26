#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=install_yt_dlp.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


set -euo pipefail

# 必要なシステムパッケージ
sudo apt update && sudo apt install python3-pip python3-venv -y
python3 -m venv venv

ACTIVATE_SCRIPT="${HOME}/venv/bin/activate"

# 1. venv の存在チェック
if [ ! -f "$ACTIVATE_SCRIPT" ]; then
  echo "エラー: ${ACTIVATE_SCRIPT} が見つかりません。" >&2
  echo "先に ~/venv を作成してください（例: python3 -m venv ~/venv）。" >&2
  exit 1
fi

# 2. ffmpeg の確認・インストール（映像と音声の結合・変換に必要）
if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "ffmpeg が見つからないため、apt でインストールします..."
  sudo apt-get update
  sudo apt-get install -y ffmpeg
fi

# 3. venv を activate して最新版 yt-dlp をインストール
echo "${ACTIVATE_SCRIPT} を有効化しています..."
# shellcheck source=/dev/null
source "$ACTIVATE_SCRIPT"

echo "pip と yt-dlp（最新版）をインストール／更新しています..."
python -m pip install --upgrade pip
python -m pip install -U "yt-dlp[default,curl-cffi]"

# 仮想環境の作成（推奨）
python3 -m venv venv
source ${HOME}/venv/bin/activate

echo ""
echo "インストール完了:"
yt-dlp --version
ffmpeg -version | head -n 1

curl -fsSL https://deno.land/install.sh | sh