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
scriptFileName=install_cmdclick_dev.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly install_dir_path="${HOME}/.cmdclick2"
rm -rf "${install_dir_path}"
mkdir "${install_dir_path}"
 ~/デスクトップ/share/shell/os_goods/cmdclick2
desktop_dir_name="デスクトップ"
desktop_en="Desktop"
if ls "${HOME}" | grep -q "${desktop_en}";then
	desktop_dir_name="${desktop_en}"
fi
cp -arvf \
	"${HOME}/${desktop_dir_name}/share/shell/os_goods/cmdclick2"/. \
	"${install_dir_path}"/