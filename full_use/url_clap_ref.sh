turn_list_con ,1,
turn_list_con ,1,
turn_list_con ,1,
#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminal_size=MAX
terminalFocus=ON
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=url_clap_ref.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL="https://qiita.com/emonuh/items/fc3ea6dd6a18484216d7"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
brave-browser 		${URL} >/dev/null 2>&1 &
