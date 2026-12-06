#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=difbk_test_memo.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


exec_dfbk_diff::second_para 2
exec_dfbk_diff::dRGA_OPTION  -e "\[2\] :desk:.*aa"
exec_dfbk_diff::desk_rga_cmd  | rga -A 1  -e "[2] :desk:.*aa" "\[2\] :desk:.*test"
exec_dfbk_diff::desk_rga_v_cmd  | sed '/\[2\] :desk:.*requre/,+1d'
exec_dfbk_diff::diff_e_option 	-e


read_args:: difbk_sub_cmd lrs
GENERAL_OPTION: ,-e
V_OPTION 
dRGA_OPTION:  -de ":desk:.*de"
D_OPTION: :desk:.*dd
B_OPTION: 
DIFBK_ARGUMENT 
DIFBK_SUB_CMD : lrs
DN_OPTION 
DV_OPTION ,:desk:.*dv
J_OPTION 
LN_OPTION 
FULL_OPTION 
BK_DESK_CONTENTS 
lrs GENERAL_OPTION: ,-e

lrs GENERAL_OPTION: ,-e
E_OPTION -e
lrs_janre every
lrs dRGA_OPTION  -e ":desk:.*de"
desk_rga_cmd  | rga -A 1  -e ":desk:.*de" ":desk:.*dd"
desk_rga_v_cmd  | sed '/:desk:.*dv/,+1d'
