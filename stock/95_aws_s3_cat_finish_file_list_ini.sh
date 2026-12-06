[CMD_SECTION]
aws s3 cp s3://kitamura-t/setting/finish_list/$DATE_RANGE/finish_list.txt - > $FILE_DIR/finish_file_list_$DATE.txt
 
[CMD_VARIABLE_SECTION]
$DATE_RANGE=$(number=$(TZ='Asia/Tokyo' date '+%d'); echo $number-$((number + 3)))
$FILE_DIR=${HOME}/Desktop/share/gd/マイドライブ/kitamura/project/sports/dev/aws/log
$DATE=$(date '+%y%m%d_%H%M')
 
[SETTING_SECTION]
$TERMINAL_ON=ON
$OPEN_WHERE=CW
$TERMINAL_SIZE=MAX
$TERMINAL_FOCUS=OFF
$EDITOR_ON=OFF
$BEFORE_COMMAND=
$AFTER_COMMAND=
$INI_FILE_NAME=95_aws_s3_cat_finish_file_list_ini.sh
