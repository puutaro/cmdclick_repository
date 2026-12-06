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
scriptFileName=aku_hld_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# echo -e "aa\nbb\ncc\ndd\nee\nff"\
# |  /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
#  	hld \
#  	-s "^aa$" \
#  	-e "^dd$" \
#  	-s "^bb$" \
#  	-e "^ee$" 
#  	# -n \
#  	 # | /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku mch -n "1:^##"
# exit 0
# echo -e "aa\nbb\ncc\ndd\nee\nff"\
# |  /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
#  	hld \
#  	-s "^aa$" \
#  	-e "^dd$" \
#  	-s "^bb$" \
#  	-e "^ee$" \
#  	-n
# exit 0
# echo -e "aa\nbb\ncc\ndd\nee\nff"\
# |  /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
#  	hld \
#  	-s "^aa$" \
#  	-e "^dd$" \
#  	-s "^bb$" \
#  	-e "^ee$" \
#  	-n
#  	exit 0
 /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
 	hld \
 	-s "CREATE[ ]+TABLE[ ]+Cards" \
 	-e "PRIMARY KEY" \
 	-s "CREATE[ ]+TABLE[ ]+MerchantGeneralBlocklists" \
 	-e "PRIMARY KEY" \
 	-l "left" \
 	-b "\n\n"\
 	"/home/xbabu/Desktop/share/upsider/core/tools/spanner/schema-migration/chronos/_init.sql"
 	 # | /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku mch -n "1:^##"

 # /home/xbabu/Desktop/share/shell/os_goods/aku/cmd/aku \
 # 	hld \
 # 	-s "CREATE[ ]+TABLE[ ]+Cards" \
 # 	-e "PRIMARY KEY" \
 # 	-s "CREATE[ ]+TABLE[ ]+MerchantGeneralBlocklists" \
 # 	-e "PRIMARY KEY" \
 # 	-n \
 # 	"/home/xbabu/Desktop/share/upsider/core/tools/spanner/schema-migration/chronos/_init.sql" | aku mch -n "1:^##"
