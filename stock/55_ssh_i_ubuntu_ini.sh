[CMD_SECTION]
ssh -i $KEY_PATH -o StrictHostKeyChecking=no ubuntu@$(aws ec2 describe-instances --query "Reservations[].Instances[?Tags[?contains(Value, '$INSTANCE_NAME')] && State.Name == 'running'].PublicDnsName" --output text)
 
[CMD_VARIABLE_SECTION]
$KEY_PATH=$HOME/Desktop/share/gd/マイドライブ/kitamura/project/sports/dev/aws/cer/soguu_motcap_cpu.pem
$INSTANCE_NAME=kitamura-gpu-2
 
[SETTING_SECTION]
$TERMINAL_ON=ON
$OPEN_WHERE=CW
$TERMINAL_SIZE=MAX
$TERMINAL_FOCUS=ON
$EDITOR_ON=OFF
$BEFORE_COMMAND=
$AFTER_COMMAND=
$INI_FILE_NAME=55_ssh_i_ubuntu_ini.sh
