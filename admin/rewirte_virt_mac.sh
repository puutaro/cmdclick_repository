#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=rewirte_virt_mac.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
VM_NAME="bubuntu24.04_capture12"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# 💡 設定項目
# 新しいMACアドレス（指定がない場合は下部でランダム生成も可能）
# ここでは例としてランダムに生成するロジックを入れています
NEW_MAC=$(printf '52:54:00:%02x:%02x:%02x\n' $((RANDOM%256)) $((RANDOM%256)) $((RANDOM%256)))

echo "対象仮想マシン: ${VM_NAME}"
echo "新しいMACアドレス: ${NEW_MAC}"

# 1. 仮想マシンの稼働状態を確認
VM_STATUS=$(sudo virsh domstate "${VM_NAME}" 2>/dev/null)

if [ -z "${VM_STATUS}" ]; then
    echo "エラー: 仮想マシン '${VM_NAME}' が見つかりません。"
    exit 1
fi

if [ "${VM_STATUS}" != "shut off" ]; then
    echo "エラー: 仮想マシンが停止していません（現在の状態: ${VM_STATUS}）。"
    echo "完全にシャットダウンしてから実行してください。"
    exit 1
fi

# 2. 一時的なXMLファイルの作成
TMP_XML=$(mktemp /tmp/vm_config_XXXXXX.xml)

# 3. 現在のXML設定をエクスポート
sudo virsh dumpxml "${VM_NAME}" > "${TMP_XML}"

# 4. sedを使って、<mac address='...'/> の部分を置換
# 複数NICがある場合はすべて置換されてしまうため注意
sudo sed -i -E "s/<mac address='[^']+'\/>/<mac address='${NEW_MAC}'\/>/g" "${TMP_XML}"

# 5. 編集したXMLをKVMに再定義（反映）
sudo virsh define "${TMP_XML}"

# 6. 後片付け
rm -f "${TMP_XML}"

echo "完了しました！ '${VM_NAME}' のMACアドレスを ${NEW_MAC} に更新しました。"
