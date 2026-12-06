#!/bin/bash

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
scriptFileName=setting_latest_note.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 

readonly NVM_LATEST_VERSION="$(\
	gh release view \
		--repo https://github.com/nvm-sh/nvm \
		--json tagName \
		--jq .tagName\
)"
# NVMのインストールスクリプトを実行
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_LATEST_VERSION}/install.sh | bash

# 設定を現在のシェルに反映
# NVMの環境変数を現在のシェルセッションに読み込み
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# xdotool type "source $HOME/.bashrc"
# xdotool key Return
echo "最新のNode.js LTSをインストール中..."
nvm install --lts
nvm use --lts
nvm alias default 'lts/*'

# バージョンの確認
echo "インストールが完了しました："
echo "Node.js: $(node -v)"
echo "npm: $(npm -v)"