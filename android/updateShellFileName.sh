#!/bin/bash


### LABELING_SECTION_START
# update
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo="ON"
editExecute="ALWAYS"
terminalSizeType="SHORT"
historySwitch="ON"
setVariableTypes="word:CB=on!off,word2:MDIR="
setVariableTypes="word:CB=3!2"
setVariableTypes="word3:CB=a!2"
setVariableTypes="wordnum:NUM=0..1000!1"
setVariableTypes="wordnumb:NUMB=0..1000!1|bash '${0}'"
setVariableTypes="word5:RO="
setVariableTypes="word6:BTN="
setVariableTypes="word7:H="
setVariableTypes="word8:DT="
setVariableTypes="word9:CLR="
setVariableTypes="word10:BTN="
setVariableTypes="word20cbb:CBB=1!2222222222222!33333333333333|bash '${0}'"
setVariableTypes="word20ecb:ECB=adag!123!456"
setVariableTypes="word22ecbb:ECBB=1!123!456|bash '${0}'"
setVariableTypes="word23flb:FLB=bash '${0}'"
setVariableTypes="word24dirb:DIRB=bash '${0}'"
setVariableTypes="wordEB:EB=bash '${0}'"
setVariableTypes="wordCLRB:CLRB=bash '${0}'"
beforeCommand="echo before"
afterCommand="echo after"
scriptFileName="updateShellFileName.sh"
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
word="on"
##dumm2
word2="hello"
word="3"
#dummy
word3="2"
wordnum="8"
wordnumb="0"
word4='　"ad '
word5="1234"
word6="BackStack am broadcast -a 'com.puutaro.commandclick.url.launch' --es url 'https://megamich.com/jk/48640_2.html' > /dev/null"
word7="123"
word8="2023-1-15"
word9="#FF776FFF"
word10="echo '${0}'"
word20cbb="1"
word20ecb="赤坂"
word22ecbb="1"
word23flb=""
word24dirb=""
wordEB="wordeb"
wordCLRB="wordCLRB"
### CMD_VARIABLE_SECTION_END



### Please write bellow with shell script


case "${1:-}" in
	"")
		;;
	"1") 
		echo "--${1}--"
		exit 0
		;;
	*) 
		echo "%%%-${1}-%%%"
		exit 0
		;;
esac
echo ${word} ${word2}