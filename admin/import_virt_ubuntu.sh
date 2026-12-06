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
scriptFileName=import_virt_ubuntu.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcDir=/home/xbabu/デスクトップ/share/temp/virtsh
vmName="bubuntu24.04_capture"
targetDiskDir="/var/lib/libvirt/images"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

# 1. 必須ファイルの存在確認
echo "==> 移行元ファイルを確認しています: $srcDir"
if [ ! -f "$srcDir/${vmName}.qcow2" ]; then
    echo "エラー: ディスクイメージが見つかりません -> $srcDir/${vmName}.qcow2"
    exit 1
fi

if [ ! -f "$srcDir/${vmName}.xml" ]; then
    echo "エラー: XML設定ファイルが見つかりません -> $srcDir/${vmName}.xml"
    exit 1
fi

# 2. ディスクイメージを libvirt の領域へコピー
echo "==> ディスクイメージを $targetDiskDir/ へコピーしています..."
sudo cp -v "$srcDir/${vmName}.qcow2" "$targetDiskDir/"

# 3. 作業用の一時XMLファイルを作成し、ディスクパスを移行先に合わせて調整
TEMP_XML="/tmp/${vmName}.xml"
cp "$srcDir/${vmName}.xml" "$TEMP_XML"

echo "==> XML内のディスクパスを調整しています..."
python3 -c "
import xml.etree.ElementTree as ET
xml_path = '$TEMP_XML'
tree = ET.parse(xml_path)
root = tree.getroot()
for disk in root.findall('.//devices/disk'):
    if disk.get('device') == 'disk':
        source = disk.find('source')
        if source is not None:
            source.set('file', '$targetDiskDir/$vmName.qcow2')
tree.write(xml_path, encoding='utf-8', xml_declaration=True)
"

# 4. libvirtへ仮想マシンを定義（インポート）
echo "==> libvirt に仮想マシンを定義（インポート）しています..."
sudo virsh define "$TEMP_XML"

# 5. 一時ファイルの削除
rm -f "$TEMP_XML"

echo "==> 移行先のインポート処理が完了しました！"
echo "登録された仮想マシンの状態:"
sudo virsh dominfo "$vmName"
