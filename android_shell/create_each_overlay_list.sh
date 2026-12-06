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
scriptFileName=create_each_overlay_list.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


getPartList(){
	local prefix="${1}"
	find /home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart \
	| grep "${prefix}" | grep "png$" | head -1 | dirname $(cat) | awk -v dirPath="$(cat)" 'BEGIN{
		argList[0] = 0
		argList[1] = 90
		argList[2] = 180
		argList[3] = 270
		for(h = 0; h < 2; h++){
			for(i = 0; i < 4; i++){
				arg = argList[i]
				fileName = sprintf("%s%s.png", "'$prefix'", arg)
				printf "%s/%s\n", dirPath, fileName
			}
		}
	}'
}
cat \
	<(getPartList "center_land_") \
	<(getPartList "earth_left_rand_") \
	<(getPartList "top_rand_space_") \
| xclip -selection c
readonly con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo -n "${con}"  | xclip -selection c
exit 0

echo 
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/center_land_0.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/center_land_90.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/center_land_180.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/center_land_270.png

/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/center_land_0.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/center_land_180.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/center_land_270.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/center_land_90.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/earth_right_space_rotate_0.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/earth_right_space_rotate_180.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/earth_right_space_rotate_270.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/earth_right_space_rotate_90.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/top_rand_space_0.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/top_rand_space_180.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/top_rand_space_270.png
/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/cc_default_image/earth/overLayPart/top_rand_space_90.png




