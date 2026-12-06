[CMD_SECTION]
INSTANCE_ID=$(aws ec2 describe-instances --query "Reservations[].Instances[?Tags[?contains(Value, '$INSTANCE_NAME')] && State.Name == 'stopped'].InstanceId" --output text);\
aws ec2 start-instances --instance-id ${INSTANCE_ID}
 
[CMD_VARIABLE_SECTION]
$INSTANCE_NAME=gpu-4
 
[SETTING_SECTION]
$TERMINAL_ON=ON
$OPEN_WHERE=CW
$TERMINAL_SIZE=MAX
$TERMINAL_FOCUS=OFF
$EDITOR_ON=OFF
$BEFORE_COMMAND=
$AFTER_COMMAND=aws ec2 describe-instances --output=table --query 'Reservations[*].Instances[*].{name:Tags[?Key==`Name`].Value|[0],id:InstanceId,state:State.Name,PublicDnsName:PublicDnsName}'
$INI_FILE_NAME=start_one_instance_ini.sh
