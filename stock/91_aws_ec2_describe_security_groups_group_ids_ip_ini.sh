[CMD_SECTION]
#execute command
aws ec2 describe-security-groups --group-ids $SG_G --output table
#describe sg-g list
aws ec2 describe-instances --query "Reservations[].Instances[?Tags[?contains(Value, '$INSTANCE_NAME')] ].SecurityGroups[0].[GroupName, GroupId]" --output text
 
[CMD_VARIABLE_SECTION]
$INSTANCE_NAME="gpu-6"
$SG_G=$(ip_list=($(aws ec2 describe-instances --query "Reservations[].Instances[?Tags[?contains(Value, '${AWS_EC2_INSTANCE_NAME}')] ].SecurityGroups[0].GroupId" --output text)); echo ${ip_list[0]}) 
 
[SETTING_SECTION]
$TERMINAL_ON=ON
$OPEN_WHERE=CW
$TERMINAL_SIZE=MAX
$TERMINAL_FOCUS=OFF
$EDITOR_ON=OFF
$BEFORE_COMMAND=
$AFTER_COMMAND=
$INI_FILE_NAME=91_aws_ec2_describe_security_groups_group_ids_ip.ini
