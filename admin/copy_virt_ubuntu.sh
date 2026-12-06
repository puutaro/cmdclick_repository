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
scriptFileName=copy_virt_ubuntu.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
vmName="bubuntu24.04_capture"
destDir="/home/haumi/デスクトップ/share/temp/virtsh"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

# 実行ユーザー名とホームディレクトリをコマンドで動的に取得
CURRENT_USER=$(whoami)
USER_HOME=$(getent passwd "$CURRENT_USER" | cut -d: -f6)
destDir="$USER_HOME/デスクトップ/share/temp/virtsh"
sudo rm -rf "${destDir}"
sudo mkdir -p "${destDir}"
sudo chown -R "$CURRENT_USER:$CURRENT_USER" "$destDir"
sudo chmod -R 777 "$destDir"

# 1. 宛先ディレクトリの作成
echo "==> 宛先ディレクトリを確認・作成しています: $destDir"
sudo mkdir -p "$destDir"

# 2. 仮想マシンの存在確認
if ! sudo virsh dominfo "$vmName" &>/dev/null; then
    echo "エラー: 仮想マシン '$vmName' が見つかりません。"
    exit 1
fi

# 3. XML設定ファイルのエクスポート
XML_PATH="$destDir/${vmName}.xml"
echo "==> XML設定ファイルを出力しています -> $XML_PATH"
sudo virsh dumpxml "$vmName" > "$XML_PATH"

# 4. XMLからMACアドレスを削除（移行先での競合を防ぐため）
echo "==> XMLからMACアドレス情報を削除しています（移行先で自動生成されます）..."
sudo sed -i '/<mac address=/d' "$XML_PATH"
# *Verification:* `grep "mac address" "$XML_PATH"` を実行し、該当行が削除されている（出力が何もない）ことを確認します。

# 5. ディスクイメージのパス取得
echo "==> 仮想ディスクのパスを解析しています..."
DISK_PATH=$(python3 -c "
import xml.etree.ElementTree as ET
import subprocess
try:
    xml_data = subprocess.check_output(['sudo', 'virsh', 'dumpxml', '$vmName'])
    root = ET.fromstring(xml_data)
    for disk in root.findall('.//devices/disk'):
        if disk.get('device') == 'disk':
            source = disk.find('source')
            if source is not None and 'file' in source.attrib:
                print(source.attrib['file'])
                break
except Exception:
    pass
" 2>/dev/null || true)

# フォールバック（Python解析に失敗した場合）
if [ -z "$DISK_PATH" ]; then
    DISK_PATH=$(sudo virsh domblklist "$vmName" | awk 'NR>2 {print $2}' | grep -E '\.(qcow2|img|raw)$' | head -n 1)
fi

if [ -z "$DISK_PATH" ] || [ ! -f "$DISK_PATH" ]; then
    echo "エラー: ディスクイメージのパスを特定できませんでした。"
    exit 1
fi

echo " -> ディスクパス: $DISK_PATH"

# 6. ディスクイメージのコピー（大容量のため時間がかかります）
echo "==> ディスクイメージをコピーしています（容量が大きい場合は時間がかかります）..."
sudo cp -v "$DISK_PATH" "$destDir/"

# 7. ユーザー権限の調整（実行ユーザーの所有に変更）
echo "==> ファイルの所有権を $CURRENT_USER に変更しています..."
sudo chown -R "$CURRENT_USER:$CURRENT_USER" "$destDir"

echo "==> すべての処理が完了しました！"
ls -lh "$destDir"
