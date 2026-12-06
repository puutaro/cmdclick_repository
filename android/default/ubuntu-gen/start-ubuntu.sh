#!/system/bin/sh

gen_root_dir="/data/user/0/com.puutaro.commandclick/files/ubuntu-gen"
# gen_root_dir="/data/local/tmp/ubuntu-gen"
folder="ubuntuARM64-fs"
export ANDROID_ROOT=/system
cd "${gen_root_dir}"
proot_cmd="${gen_root_dir}/proot/bin/proot-userland"
cd $(dirname $0)
# unset LD_PRELOAD
# export HOME=/home/shell
# export SHELL=/system/bin/sh
# export TMPDIR=/data/local/tmp
# export LD_LIBRARY_PATH=
# Java doesn't work in PRoot when started from /usr/bin/java symlink, so we have to put a path to java binary into PATH, and Java 6 fails on Samsung devices
# JAVA_PATH=/usr/lib/jvm/default-java/jre/bin:/usr/lib/jvm/default-java/bin
# ls usr/lib/jvm/java-7-openjdk-*/bin > /dev/null 2>&1 && JAVA_PATH=/`echo usr/lib/jvm/java-7-openjdk-*/jre/bin`:/`echo usr/lib/jvm/java-7-openjdk-*/bin`
# export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:${JAVA_PATH}:/usr/bin:/sbin:/bin
# export "LD_PRELOAD=${gen_root_dir}/libdisableselinux.so ${gen_root_dir}/libandroid-shmem.so"
export PROOT_FORCE_FOREIGN_BINARY=1
export PROOT_TMPDIR=`pwd`/tmp
export PROOT_TMP_DIR=$PROOT_TMPDIR
export TZ="`getprop persist.sys.timezone`"
ubuntuDir="${gen_root_dir}/${folder}"
outpuDir="${ubuntuDir}/root"
rm "${outpuDir}/test.txt"
cp "${gen_root_dir}/startup.sh" ${gen_root_dir}/${folder}/root/
## unset LD_PRELOAD in case termux-exec is installed
###unset LD_PRELOAD
command="${proot_cmd}"
###command+=" --link2symlink"
command+=" -0"
# command+=" -q ${gen_root_dir}/x86_64_qemu-arm-static"
command+=" -r $folder"
if [ -n "$(ls -A binds)" ]; then
for f in binds/* ;do
. $f
done
fi
ls -l ${proot_cmd}
${gen_root_dir}/hello

# command+=" -q ${gen_root_dir}/qemu-arm-static"
# command+=" -b /system/bin/sh:/bin/sh"
command+=" -b /dev"
command+=" -b /proc"
command+=" -b /system"
command+=" -b /sys -b /data"
## uncomment the following line to have access to the home directory of termux
#command+=" -b /data/data/com.termux/files/home:/root"
## uncomment the following line to mount /sdcard directly to /
#command+=" -b /sdcard"
command+=" -w /root"
command+=" /usr/bin/env -i"
command+=" HOME=/root"
command+=" PATH=/usr/local/sbin:/usr/local/bin:/bin:/usr/bin:/sbin:/usr/sbin:/usr/games:/usr/local/games"
command+=" TERM=$TERM"
command+=" LANG=C.UTF-8"
command+=" apt list"
# command+=" /usr/bin/apt update"
com="$@"
if [ -z "$1" ];then
sh -c "$command"
else
$command -c "$com"
fi
ls "${outpuDir}"
cat "${outpuDir}/test.txt"