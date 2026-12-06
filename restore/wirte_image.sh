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
scriptFileName=wirte_image.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcDev=
destDir=
imageName="haumi"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -Eeuo pipefail

imagePath="${destDir}/${imageName}.img"
mapPath="${destDir}/${imageName}.map"
imageDir="${destDir}/write_imageDir"
hashPath="${imageDir}/hash.txt"

# 入力値の確認
if [[ -z "${srcDev}" || -z "${destDir}" ]]; then
    echo "ERROR: srcDev と destDir を設定してください。" >&2
    exit 1
fi

if [[ ! -b "${srcDev}" ]]; then
    echo "ERROR: ソースデバイスが存在しないか、ブロックデバイスではありません: ${srcDev}" >&2
    exit 1
fi

if [[ ! -d "${destDir}" || ! -w "${destDir}" ]]; then
    echo "ERROR: 保存先ディレクトリが存在しないか、書き込みできません: ${destDir}" >&2
    exit 1
fi

if [[ -e "${imagePath}" || -e "${mapPath}" ]]; then
    echo "ERROR: 既存のイメージまたはmapファイルが存在します。上書きを防ぐため中止します。" >&2
    exit 1
fi

# 元デバイスの容量を記録
expectedSize=$(sudo blockdev --getsize64 "${srcDev}")

echo "Source: ${srcDev}"
echo "Image:  ${imagePath}"
echo "Size:   ${expectedSize} bytes"
echo "ddrescueによるイメージ作成を開始します。"

# ディスク全体をイメージ化
sudo ddrescue -n \
    "${srcDev}" \
    "${imagePath}" \
    "${mapPath}"

# イメージファイルの存在とサイズを確認
if [[ ! -f "${imagePath}" ]]; then
    echo "ERROR: イメージファイルが作成されていません。" >&2
    exit 1
fi

actualSize=$(stat -c '%s' "${imagePath}")

if [[ "${actualSize}" -ne "${expectedSize}" ]]; then
    echo "ERROR: イメージサイズが元デバイスと一致しません。" >&2
    echo "Expected: ${expectedSize}, Actual: ${actualSize}" >&2
    exit 1
fi

# ddrescueのmapファイルを検査
echo "ddrescueの回収状況を確認します。"
sudo ddrescuelog -t "${mapPath}"

# 未回収領域がないか、mapファイルの状態を判定
if ! sudo ddrescuelog -D "${mapPath}"; then
    echo "ERROR: 未回収領域が残っている可能性があります。" >&2
    echo "ハッシュ保存は行いません。mapファイルを確認してください。" >&2
    exit 1
fi

# イメージを読み取り、全体を正常に読み出せるか確認
echo "イメージファイルを読み取り確認します。"
if ! sha256sum "${imagePath}" > /dev/null; then
    echo "ERROR: イメージファイルを読み取れません。" >&2
    exit 1
fi

# 正常性確認後にハッシュを保存
mkdir -p "${imageDir}"

echo "SHA-256 hash:"
sha256sum "${imagePath}" | tee "${hashPath}"

echo "完了: ${imagePath}"
echo "ハッシュ: ${hashPath}"
