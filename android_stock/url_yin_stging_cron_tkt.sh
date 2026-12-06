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
scriptFileName=url_yin_stging_cron_tkt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL=https://www.notion.so/upsiders/VITAL-staging-kubernetes-cron-job-1a693c7ce32d802b8c63e0a5bda98472
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
google-chrome 		${URL} >/dev/null 2>&1 &
