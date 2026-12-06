#!/bin/bash

# gen_root_dir="/data/user/0/com.puutaro.commandclick/files/ubuntu-gen"
gen_root_dir="/data/local/tmp/ubuntu-gen"
cd "${gen_root_dir}"
proot_cmd="${gen_root_dir}/proot/bin/proot"
cd $(dirname $0)
## unset LD_PRELOAD in case termux-exec is installed
###unset LD_PRELOAD
command="${proot_cmd}"
###command+=" --link2symlink"
command+=" -0"
command+=" -r $folder"
if [ -n "$(ls -A binds)" ]; then
for f in binds/* ;do
. $f
done
fi
command+=" -b /dev"
command+=" -b /proc"
## uncomment the following line to have access to the home directory of termux
#command+=" -b /data/data/com.termux/files/home:/root"
## uncomment the following line to mount /sdcard directly to /
#command+=" -b /sdcard"
command+=" -w /root"
# command+=" /usr/bin/env -i"
command+=" /usr/bin/env -i"
command+=" HOME=/root"
command+=" PATH=/usr/local/sbin:/usr/local/bin:/bin:/usr/bin:/sbin:/usr/sbin:/usr/games:/usr/local/games"
command+=" TERM=$TERM"
command+=" LANG=C.UTF-8"
command+=" apt update"
com="$@"
if [ -z "$1" ];then
exec $command
else
$command -c "$com"
fi