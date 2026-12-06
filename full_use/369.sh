#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ALWAYS
setVariableTypes="word:CB=hello world!hello gui,word2:DT="
setVariableTypes="word:CB=aa!bb,word3:CB=II!OO"
beforeCommand=
afterCommand=
afterCommand=
scriptFileName=369.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
shellArgs='aa  "122'
shellArgs='aa  1224'
shellArgs='aa  1225'
shellArgs1="aa  1225"
# aa
word="hello world"
word=aa
word2=2022-11-14
word3=II
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


echo "1 ${1}"
echo "2 ${2}"
echo "3 ${3}" 
echo "${word}"
echo "${word2}"
