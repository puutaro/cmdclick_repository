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
scriptFileName=ssh_to_haumi_set.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


REMOTE_HOST="192.168.0.6"
REMOTE_USER="haumi"
REMOTE_HOME="/home/${REMOTE_USER}"
SECRET_KEY_NAME="rsa"
SECRET_KEY_ID="id_rsa"
PASSWORD=1621
# SERVER_SSHD_CONFIG_PATH="/etc/ssh/sshd_config"
CLIENT_USER_SSH_DIR="$HOME/.ssh"
CLIENT_USER_SSH_CONFIG_PATH="$HOME/.ssh/config"
###server setting
# sudo sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config #
# sudo service sshd restart

###client setting
##key create
ssh-keygen -t  ${SECRET_KEY_NAME}
##key transfer to server 
ssh-copy-id ${REMOTE_USER}@${REMOTE_HOST}
# ##key setting to server 
# sshpass -p  ${PASSWORD} ssh ${REMOTE_USER}@${REMOTE_HOST} "cat ~/.ssh/${SECRET_KEY_ID}.pub >> authorized_keys"
##ssh setting to server 
# ssh -t ${REMOTE_USER}@${REMOTE_HOST} "sudo sed -i 's/PasswordAuthentication yes/PasswordAuthentication no/'"
# ssh -t ${REMOTE_USER}@${REMOTE_HOST}  "sudo sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config "
# #permission to server
# sshpass -p  ${PASSWORD} ssh ${REMOTE_USER}@${REMOTE_HOST} "mkdir -p ${REMOTE_HOME}/.ssh/authorized_keys"
# sshpass -p  ${PASSWORD} ssh -t ${REMOTE_USER}@${REMOTE_HOST} "echo ${PASSWORD} sudo -S chmod go-w ${REMOTE_HOME}/"
# sshpass -p  ${PASSWORD} ssh -t ${REMOTE_USER}@${REMOTE_HOST} "echo ${PASSWORD} sudo -S chmod 701 ${REMOTE_HOME}/.ssh"
# sshpass -p  ${PASSWORD} ssh -t ${REMOTE_USER}@${REMOTE_HOST} "echo ${PASSWORD} sudo -S chmod 600 ${REMOTE_HOME}/.ssh/authorized_keys"

###config setting client
if [ ! -e "${CLIENT_USER_SSH_DIR}" ];then mkdir -p "${CLIENT_USER_SSH_DIR}"; fi
cat <<EOF >${CLIENT_USER_SSH_CONFIG_PATH}
Host *
Port 22
StrictHostKeyChecking no
UserKnownHostsFile=/dev/null

Host rhau
	HostName ${REMOTE_HOST}
	User ${REMOTE_USER}
	IdentityFile ~/.ssh/${SECRET_KEY_ID}
	StrictHostKeyChecking no
	UserKnownHostsFile=/dev/null
	RequestTTY yes
    RemoteCommand exec bash --init-file <(echo 'source ${REMOTE_HOME}/.bashrc && set -u && cd ~/デスクトップ/share/android')


EOF