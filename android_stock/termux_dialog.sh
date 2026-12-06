#!/bin/bash


### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
editExecute=NO
terminalSizeType=OFF
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=termux_dialog.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


 value="くだもの,スポーツ,乗り物,事務用品,人間関係,個人情報,動物,地名,地形,天候,家具,感覚,数え方,施設,植物,楽器,職業,菓子,身に着けるもの,身心,電化製品,類型語, 食品,食器"
termux-dialog sheet -t "キーワードを選択してください" -v "${value}"