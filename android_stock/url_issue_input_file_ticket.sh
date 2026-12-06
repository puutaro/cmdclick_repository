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
scriptFileName=url_issue_input_file_ticket.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL="https://www.notion.so/upsiders/Reissue-Card-Kitamura-1e393c7ce32d8032bbd8d6086b81a129"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
google-chrome 		${URL} >/dev/null 2>&1 &
