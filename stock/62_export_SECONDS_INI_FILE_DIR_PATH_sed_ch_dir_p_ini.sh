[CMD_SECTION]
export SECONDS_INI_FILE_DIR_PATH=$CH_DIR_PATH
export INI_FILE_DIR_PATH=${SECONDS_INI_FILE_DIR_PATH}
sed_ch_dir_path=$(echo ${SECONDS_INI_FILE_DIR_PATH} | sed 's/\//\\\//g')
sed -i 's/SECONDS_INI_FILE_DIR_PATH\=.*/SECONDS_INI_FILE_DIR_PATH='${sed_ch_dir_path}'/' /home/xbabu/Desktop/share/shell/create_open_linux/dirs/usrlocalbin/cmdclick_dir/exec_cmdclick.sh

[CMD_VARIABLE_SECTION]
$CH_DIR_PATH=${HOME}/cmdclick2
 
[SETTING_SECTION]
$TERMINAL_ON=OFF
$OPEN_WHERE=CW
$TERMINAL_SIZE=MAX
$TERMINAL_FOCUS=OFF
$EDITOR_ON=OFF
$BEFORE_COMMAND=
$AFTER_COMMAND=
$INI_FILE_NAME=62_export_SECONDS_INI_FILE_DIR_PATH_sed_ch_dir_p_ini.sh
