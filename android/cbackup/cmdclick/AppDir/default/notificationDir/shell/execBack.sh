#!/bin/bash


endlessleyEcho(){
	local prefix="${1}"
	for i in $(seq 1 1000);
	do
		echo "${prefix} backecho "
		sleep 2
	done
}


echo "### backgorund test"

endlessleyEcho "back" &

echo $USER
echo $SHELL
ls
echo "${1}" "${2}"
echo end


endlessleyEcho "front"