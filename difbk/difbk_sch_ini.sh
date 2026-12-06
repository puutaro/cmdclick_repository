#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=C
setVariableTypes=WORD=
beforeCommand=
afterCommand=
scriptFileName=difbk_sch_ini.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
WORD=delete
CON_SCH_ON=-c
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

difbk sch $WORD $CON_SCH_ON
 
