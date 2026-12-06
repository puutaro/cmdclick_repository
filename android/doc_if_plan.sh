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
scriptFileName=doc_if_plan.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 

exit 0
val=fileData
	?func=file.read
	?args=
		path=~
	?if=lastJudge
	?args=
		&target="${it}"
		&matcher="in"
		&value="aa"
		&target="cc"
		&matcher="in"
		&regex="cc"
		&glue="or"
		?if=nestJudge
		?args=
			&target="cc"
			&matcher="=="
			&value="cc"
			?func=debug
			?args=
				echo=`${it}`
		?ifBreak
		?if=nestJudge
		?args=
			&target="cc"
			&matcher="=="
			&value="dd"
			?func=debug
			?args=
				echo=`${it}`
		?ifBreak
	?if=lastJudge2
	?args=
		&target="cc"
		&matcher="=="
		&value="bb"
		?func=debug
		?args=
			echo=`${it}`
	?ifbreak=
	?func=debug
	?args=
		echo=`${it}`
	

		



