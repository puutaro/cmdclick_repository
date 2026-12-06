#!/bin/bash


### LABELING_SECTION_START
# ラベルテスト
# あああ　いいい
# qqq
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=C
setVariableTypes="WORD1=ee@12,WORD2=ああaaa cc,WORD3:CB=N!F!G"
beforeCommand='echo=after'
afterCommand="echo before3"
scriptFileName=4890.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
WORD1=ee@123
WORD2="ああaaa cc"
WORD3=N
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


#@ 【試験コマンド】
#@ ただecho するだけ
# わたしはきたむらたけゆきにほんだいすきでもいまのにほんだいきらい
echo "ああああ"
echo "${WORD1} ${WORD3} ${WORD2}"
# echo -e "### aa
# bb
## cc
#" | sed 's/^[#]\{1\}[^C]\{1\}.*//'

 
