[CMD_SECTION]
 aws ec2 revoke-security-group-ingress --group-id $SG_G  --protocol all  --cidr $CIDR
 
[CMD_VARIABLE_SECTION]
$SG_G=$(ip_list=($(aws ec2 describe-instances --query "Reservations[].Instances[?Tags[?contains(Value, '${AWS_EC2_INSTANCE_NAME}')] ].SecurityGroups[0].GroupId" --output text)); echo ${ip_list[0]})
$CIDR=$(curl -s ifconfig.me)/32
 
[SETTING_SECTION]
$TERMINAL_ON=ON
$OPEN_WHERE=CW
$TERMINAL_SIZE=MAX
$TERMINAL_FOCUS=OFF
$EDITOR_ON=OFF
$BEFORE_COMMAND=export AWS_EC2_INSTANCE_NAME=gpu-6
$AFTER_COMMAND=aws ec2 describe-security-groups --group-ids $(ip_list=($(aws ec2 describe-instances --query "Reservations[].Instances[?Tags[?contains(Value, '${AWS_EC2_INSTANCE_NAME}')] ].SecurityGroups[0].GroupId" --output text)); echo ${ip_list[0]}) --output table
$INI_FILE_NAME=52_aws_ec2_revoke_security_group_ingress_group_i.ini
