#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="srcDirPath:STXT="
setVariableTypes="destDirPath:STXT="
setVariableTypes="extend:STXT="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=extract_extend.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcDirPath=/media/xbabu/video/ups_bk/bk
destDirPath=/media/xbabu/video/ups_bk/outimage
extend="jpeg|jpg|png|webp|xcf|svg"
# "jpeg|jpg|png|webp|xcf"
maxSize="500000M"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

mkdir -p "${destDirPath}"

# 対象ファイルを配列に取得（maxSize以下かつ指定拡張子のみ）
mapfile -d '' files < <(
		find "${srcDirPath}" \
		-type f -size "-${maxSize}" \
		-regextype posix-extended \
		-regex ".*\.(${extend})" -print0\
	)

total=${#files[@]}
if [ "${total}" -eq 0 ]; then
	echo "対象ファイルが見つかりませんでした。"
	exit 0
fi

count=0
for file in "${files[@]}"; do
	((count++))
	percent=$((count * 100 / total))
	
	# \r で行頭に戻り、\033[K で行末までの前の表示ゴミを消去して上書き表示
	printf "\r\033[K%3d%% %d/%d %s" "${percent}" "${count}" "${total}" "${file}"
	
	cp -f -t "${destDirPath}/" "${file}"
done

# 最後に改行を入れて完了メッセージを表示
printf "\n完了しました（全 %d 件）\n" "${total}"
