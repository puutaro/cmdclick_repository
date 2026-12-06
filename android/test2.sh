#!/bin/bash

clean_up(){
	echo "parent killed"
	exit 0
}

trap 'clean_up' TERM


parent_pid="${PPID}"
echo "${parent_pid}"
while :
do
	# is_parent=$(ps -p "$parent_pid" | grep "$parent_pid" | grep -v grep)
	# if [ -z "${is_parent}" ];then
	# 	exit 0
	# fi
	sleep 1
	echo aa
done

wait

exit 0
echo "$val"
exit 0
sleep 60

exit 0
set -ue

echo 000
echo "${0}"

cat "${0}" | awk '{
 if(\
 $0 ~ "cat" \
 && $0 ~  "${0}" \
 ) next
 print "--"$0
}'

exit 0
