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
scriptFileName=remove_clone2_mac.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
vmName="bubuntu24.04_capture-clone2"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

XML_PATH="/tmp/${vmName}.xml"

# 1. 仮想マシンの存在確認
if ! sudo virsh dominfo "$vmName" &>/dev/null; then
    echo "エラー: 仮想マシン '$vmName' が見つかりません。"
    exit 1
fi

# 2. XML設定ファイルのエクスポート
echo "==> 仮想マシン '$vmName' のXMLをエクスポートしています..."
sudo virsh dumpxml "$vmName" > "$XML_PATH"

# 3. XMLからMACアドレスを削除
echo "==> XMLからMACアドレス情報を削除しています..."
sudo sed -i '/<mac address=/d' "$XML_PATH"

# 4. 仮想マシンの再定義（新しいMACアドレスが自動生成されます）
echo "==> 仮想マシンを再定義しています..."
sudo virsh define "$XML_PATH"

# 5. 一時ファイルの削除
echo "==> 一時ファイルを削除しています..."
sudo rm -f "$XML_PATH"

echo "==> すべての処理が完了しました！新しく割り当てられたMACアドレス:"
sudo virsh dumpxml "$vmName" | grep -i "mac address" || true