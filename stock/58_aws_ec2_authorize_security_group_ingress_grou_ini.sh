[CMD_SECTION]
aws ec2 authorize-security-group-ingress --group-id $SG_G --protocol all  --cidr $MYIP/32
 
[CMD_VARIABLE_SECTION]
$SG_G=$(ip_list=($(aws ec2 describe-instances --query "Reservations[].Instances[?Tags[?contains(Value, '$AWS_EC2_INSTANCE_NAME')] ].SecurityGroups[0].GroupId" --output text)); echo ${ip_list[0]})
$MYIP=$(curl -s ifconfig.me)
 
[SETTING_SECTION]
$TERMINAL_ON=ON
$OPEN_WHERE=CW
$TERMINAL_SIZE=MAX
$TERMINAL_FOCUS=OFF
$EDITOR_ON=OFF
$BEFORE_COMMAND=export AWS_EC2_INSTANCE_NAME=gpu-2;export AWS_IP_LIST_TEXT_PATH="${HOME}/Desktop/share/gd/マイドライブ/kitamura/project/sports/dev/aws/setting/ip_list.txt"
$AFTER_COMMAND=aws ec2 describe-security-groups --group-ids $(ip_list=($(aws ec2 describe-instances --query "Reservations[].Instances[?Tags[?contains(Value, '$AWS_EC2_INSTANCE_NAME')] ].SecurityGroups[0].GroupId" --output text)); echo ${ip_list[0]}) --output table ;echo "$(sort -i ${AWS_IP_LIST_TEXT_PATH} | uniq)" > ${AWS_IP_LIST_TEXT_PATH}
$INI_FILE_NAME=58_aws_ec2_authorize_security_group_ingress_grou_ini.sh
