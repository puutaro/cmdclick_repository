#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=ON
editExecute=ONCE
setVariableTypes="genre:CB=all!end!start!exit!all_finish!rename"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=log_archive.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
genre=all
include=
exclude=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


case "${1:-}" in
    "");;
    *) genre="${1}"
    ;;
esac

cat /mnt/bigvol/bigshare/娯楽/move/achive/press_log.txt \
| column -s -t \
| awk \
    -v genre="${genre}"\
    -v include_word="${include}"\
    -v exclude_word="${exclude}"\
 '
    # 単位をGiB換算するための関数（修正版）
    function to_gib(val,   num, unit) {
        if (val == "" || val == "-") return 0
        
        # 文字列から数値部分（整数・少数）のみを抽出
        match(val, /[0-9.]+/)
        if (RLENGTH <= 0) return 0
        num = substr(val, RSTART, RLENGTH) + 0
        
        # 数値以降の文字列（単位）を抽出して大文字に変換
        unit = toupper(substr(val, RSTART + RLENGTH))
        
        # 単位に合わせてGiBへ換算 (MiBも0にならず計算されます)
        if (unit ~ /T/) return num * 1024       # TiB / TB
        if (unit ~ /M/) return num / 1024       # MiB / MB
        if (unit ~ /K/) return num / (1024^2)   # KiB / KB
        return num                              # 指定なし、またはGiB / GB
    }

    BEGIN {
        display_count = 0
        date_count = 0
    }
    {
        grep_genre = sprintf("\t%s\t", toupper(genre))
        if(genre != "all" && $0 !~ grep_genre) {
            next
        }
        if(include_word != "" && $0 !~ include_word){
            print "include"
            next
        }
        if(exclude_word != "" && $0 ~ exclude_word){
            next
        }
        # 表示用に行データを配列に保持
        lines[display_count] = $0
        
        # 1列目を日付と仮定し、最新日のデータを集計
        current_date = $1
        gsub(/_.*/, "", current_date)
        machin_label = $3
        if (current_date != last_date) {
            last_date = current_date
            total_input_num[current_date] = 0
            total_input_gib[current_date] = 0
            total_output_gib[current_date] = 0
            date_count++
            date_list[date_count] = current_date
        }
        
        # 4列目と5列目の容量をGiBに換算して加算
        if($0 ~ /\tEND\t/) {
            total_input_gib[current_date] += to_gib($4)
            total_output_gib[current_date] += to_gib($5)
            total_input_num[current_date]++
        }
        
        display_count++
    }
    END {
        # データの出力
        for (i = 0; i < display_count; i++) {
            if (i % 2 == 1) {
                printf "\033[48;5;194m%s\033[0m\n", lines[i]   # 薄い黄緑背景
            } else {
                print lines[i]
            }
        }
        
        # 最後に最新日の総容量を表示
        if (display_count <= 0) exit
        print "--------------------------------------------------"
        times = 1
        for(i=date_count; i>=1; i--){
            if(times > 5) continue
            current_date = date_list[i]
            printf "\033[48;5;194m%s\t%05.1fGib(%05.1fGib->%05.1fGib)\t%3d\033[0m\n", \
                current_date, \
                total_input_gib[current_date] - total_output_gib[current_date], \
                total_input_gib[current_date], \
                total_output_gib[current_date], \
                total_input_num[current_date]
            times++
        }
    }' \
    | less -XR +G
# | less -XR
