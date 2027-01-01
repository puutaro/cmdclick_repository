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
scriptFileName=install_ollama.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


set -euo pipefail

ACTIVATE_SCRIPT="${HOME}/venv/bin/activate"

# 1. venv の存在チェック
if [ ! -f "$ACTIVATE_SCRIPT" ]; then
  echo "エラー: ${ACTIVATE_SCRIPT} が見つかりません。" >&2
  echo "先に ~/venv を作成してください（例: python3 -m venv ~/venv）。" >&2
  exit 1
fi


# 3. venv を activate して最新版 yt-dlp をインストール
echo "${ACTIVATE_SCRIPT} を有効化しています..."
# shellcheck source=/dev/null
source "$ACTIVATE_SCRIPT"

curl -fsSL https://ollama.com/install.sh | sh

python -m pip install --upgrade pip
python -m pip install --upgrade ollama
# ollama pull qwen2.5:14b
ollama pull qwen2.5:14b

