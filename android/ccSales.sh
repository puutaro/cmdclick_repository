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
scriptFileName=ccSales.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
readonly sales_src="
Graphic art browser
Scraping by fannel
Multiple extend browser by fannel
URL history that integrates tab functionality and history
QR scanner which enable multiple scan
The world's only browser with Ubuntu
Graphical url history
Wide panorama by transparent UI
Graphcal gimic
Break browser's limits
Unlimit browser
" 
readonly sales=$(\
	echo "${sales_src}" \
	| awk '{
		gsub(/^[ \t]*/, "", $0)
		gsub(/[ \t]*$/, "", $0)
		if(!$0) next
		print $0
	}')

# echo "${sales}" | shuf | head -1

awk \
	-v sales="${sales}" \
	-v seed="${RANDOM}" \
'
function rnd_phraze(list, listLen){
	rnd_index = int( (rand() * 100) % listLen + 1)
	return list[rnd_index]
}
BEGIN {
	srand(seed);
	salesListLen = split(sales, salesList, "\n")
	width = 5
	height = 50
	outPrazes = ""
	twoBlank = "  "
	for(i=1; i<=height; i++){
		for(j=1; j<=width; j++){
			outPrazes = sprintf(\
				"%s%s%s", \
				outPrazes, \
				twoBlank, 
				rnd_phraze(salesList, salesListLen)\
			)
			gsub(/^[ ]+/, "", outPrazes)
			gsub(/\n[ ]+/, "\n", outPrazes)
		}
		outPrazes = sprintf("%s\n", outPrazes)
	}
	print outPrazes

}'  | xclip -selection c
con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo "${con}"  | xclip -selection c