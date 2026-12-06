[CMD_SECTION]
aws ec2 describe-instances --output=table --query 'Reservations[*].Instances[*].{name:Tags[?Key==`Name`].Value|[0],id:InstanceId,state:State.Name,PublicDnsName:PublicDnsName}'
 
[CMD_VARIABLE_SECTION]
 
[SETTING_SECTION]
$TERMINAL_ON=ON
$OPEN_WHERE=CW
$TERMINAL_SIZE=MAX
$TERMINAL_FOCUS=ON
$EDITOR_ON=OFF
$BEFORE_COMMAND=
$AFTER_COMMAND=
$INI_FILE_NAME=0_ls_ec2__ini.sh
