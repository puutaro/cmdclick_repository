#!/usr/bin/env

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
scriptFileName=how_to_mount_img.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
imgPath="/media/xbabu/srcimg/haumi_img/haumi.img"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

echo '
# mount img file

パーティション構成とファイルシステムを確認する
sudo fdisk -l "'${imgPath}'"


ループバックデバイスに読み取り専用で割り当てる
ここで得た値を、lsblk -f に
sudo losetup -r -f -P --show "'${imgPath}'"

ファイルシステムの種類を確認する
lsblk -f /dev/loop25p2

読み取り専用でマウントする
sudo mkdir -p /mnt/haumi_ro
# about ext4
sudo mount -o ro,norecovery /dev/loop25p2 /mnt/haumi_ro

アンマウントとデバイス解放
sudo umount /mnt/haumi_ro
sudo losetup -d /dev/loop25
念のため、確認
losetup -a | grep haumi
' | less -XR
