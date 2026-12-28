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
scriptFileName=make_dailymotion_playlist.sh
### SETTING_SECTION_END

### CMD_VARIABLE_SECTION_START
searchWordOrUrl=https://www.dailymotion.com/search/%E4%B8%89%E5%9B%BD%E5%BF%97/top-results
PLAY_LIST_PATH=/mnt/bigvol/bigshare/娯楽/move/variety2/三国志_高希希dorama/download_list.txt
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

#!/usr/bin/env bash
set -euo pipefail

# 使い方:
#   ./dm_search_sort.sh "https://www.dailymotion.com/search/%E4%B8%89%E5%9B%BD%E5%BF%97/top-results" > sorted.tsv
# または検索ワードだけ渡す場合:
#   ./dm_search_sort.sh "三国志" > sorted.tsv

# query="${1:?使い方: $0 <検索ワード または Dailymotion検索URL>}"

if [[ "$searchWordOrUrl" == http* ]]; then
  url="$searchWordOrUrl"
else
  # URLエンコード（python3使用）
  enc="$(python3 -c 'import sys,urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$searchWordOrUrl")"
  url="https://www.dailymotion.com/search/${enc}/top-results"
fi

# タイトルとURLを取得して title ごとにソート（出力: URL<TAB>TITLE）
yt-dlp --flat-playlist --no-warnings --print "%(webpage_url)s	%(title)s" "$url" \
  | sed 's/\r//g' \
  | sort -t $'\t' -k2,2 -k1,1
