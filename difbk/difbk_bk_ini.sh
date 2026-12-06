#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=ON
editExecute=C
setVariableTypes=DESC_CONTENTS=-
beforeCommand=
afterCommand=
scriptFileName=difbk_bk_ini.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
DESC_CONTENTS="alter clean message "
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

difbk bk "${DESC_CONTENTS}"
