#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="field:CB=title!url!longAd!body!hash"
setVariableTypes="curAdFile:CB=recent_story.txt!recent_free_story.txt!select_free_story.txt"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=cut_copy_story_ad.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
field=hash
curAdFile=select_free_story.txt
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly CUR_DIR_PATH=$(dirname "${0}")
readonly USE_DIR_PATH="$(dirname "${CUR_DIR_PATH}")/full_use"
readonly CUR_AD_PATH="${USE_DIR_PATH}/${curAdFile}"

cutTitle(){
	cat "${CUR_AD_PATH}" | awk '{
		if(!$0) next
		if( $0 !~ /^●/ ) next
		gsub(/● /, "", $0)
		printf $0
		exit
	}'
}
cutUrl(){
	cat "${CUR_AD_PATH}" | awk '{
		if(!$0) next
		if( $0 !~ /^https:\/\// ) next
		gsub(/\?sub_rt=share_pw.*/, "", $0)
		printf $0
		exit
	}'
}
cutAd(){
	cat "${CUR_AD_PATH}" | awk '{
		if( $0 ~ /^●/  && !title_count) {
			title_count++
			next
		}
		if( $0 ~ /^https:\/\// ) exit
		if(title_count > 0) {
			print $0
		}
	}'
}
cutLongAd(){
	cat "${CUR_AD_PATH}" | awk '{
		if(!$0) next
		if( $0 ~ /^---/  && !long_ad_count) {
			long_ad_count++
			next
		}
		if(long_ad_count > 0) {
			print $0
		}
	}'
}

cutBody(){
	cat "${CUR_AD_PATH}" | awk '{
		if( $0 ~ /---/) {
			exit
		}
		print $0
	}'
}
cutHashTag(){
	echo "#博士
#ハルキ
#ロッサ
#ハスカーナ
#緑白のカタチ
#レイテ
#ミセリウ
#エレス
#AIコントロール
#ランケル
#黒ラブ君
#ガメラ君
＃親方
＃ドクトル" | awk '{
	gsub(/^[ \t]/, "", $0)
	gsub(/[ \t]$/, "", $0)
	if(!$0) next
	printf $0" "
}'
}
copyFunc(){
	local con="$(xclip -selection c -o)"
	echo -n "${con}"
	echo ""
	case "${con}" in
		"V") return 1
			;;
	esac
}

sleep 1
case "${field}" in
	title)
		cutTitle
		;;
	url)
		cutUrl
		;;
	ad)
		cutAd
		;;
	longAd)
		cutLongAd
		;;
	body)
		cutBody
		;;
	hash)
		cutHashTag
		;;
esac |xclip -selection c
e=""
while :
do
	copyFunc
	e=$?
	case "$e" in
		1) echo miss and repeat;;
		*) break ;;
	esac
done
# readonly con="$(xclip -selection c -o)"
# echo -n "${con}"
# echo ""
