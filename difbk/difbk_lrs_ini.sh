#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=C
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=difbk_lrs_ini.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
EveryorDay=
DisplayLimit=
RandomRate=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

difbk lrs $EveryorDay $DisplayLimit $RandomRate
 
