#!/usr/bin/bash
### #!/data/data/com.termux/files/usr/bin/bash
# folder=ubuntuX86-fs
# gen_root_dir="/data/user/0/com.puutaro.commandclick/files/ubuntu-gen"
gen_root_dir="/data/local/tmp/ubuntu-gen"
cd "${gen_root_dir}"
pwd
folder=ubuntuARM64-fs

wait_spin(){
	local target_pid="${1}"
	local wait_message="${2}"
	while kill -0 "${target_pid}" 2>/dev/null
	do
	  i=$(( (i+1) %4 ))
	  printf "\r ${wait_message} $(date) "
	  sleep 1
	done
	printf "\r ${wait_message} ok "
	echo ""
}

# if [ -d "$folder" ]; then
# first=1
# echo "skipping downloading"
# fi
tarball="ubuntu.tar.gz"
# if [ "$first" != 1 ];then
# if [ ! -f $tarball ]; then
# echo "downloading ubuntu-image"
# case `dpkg --print-architecture` in
# aarch64)
# archurl="arm64" ;;
# arm)
# archurl="armhf" ;;
# amd64)
# archurl="amd64" ;;
# i*86)
# archurl="i386" ;;
# x86_64)
# archurl="amd64" ;;
# *)
# echo "unknown architecture"; exit 1 ;;
# esac
#archurl="arm64"
# wget "https://partner-images.canonical.com/core/bionic/current/ubuntu-bionic-core-cloudimg-${archurl}-root.tar.gz" -O $tarball
# fi
cur=`pwd`
mkdir -p "$folder"
cd "$folder"
echo "decompressing ubuntu image"
proot_cmd="${gen_root_dir}/proot/bin/proot"
# "/data/local/tmp/proot/bin/proot"
${proot_cmd} tar -xf ${cur}/${tarball} --exclude='dev'||:
# checksum_calc_and_write_out_to_file_pid=$!
# wait_spin \
# 	"${checksum_calc_and_write_out_to_file_pid}" \
# 	"tar.."
### proot --link2symlink tar -xf ${cur}/${tarball} --exclude='dev'||:
echo "fixing nameserver, otherwise it can't connect to the internet"
echo "nameserver 1.1.1.1" > etc/resolv.conf
cd "$cur"
# fi
mkdir -p binds
bin=start-ubuntu.sh
#bin=startARM64-ubuntu.sh
# echo "writing launch script"
# cat > $bin <<- EOM
# #!/bin/bash
# cd \$(dirname \$0)
# ## unset LD_PRELOAD in case termux-exec is installed
# ###unset LD_PRELOAD
# command="${proot_cmd}"
# ###command+=" --link2symlink"
# command+=" -0"
# command+=" -r $folder"
# if [ -n "\$(ls -A binds)" ]; then
# for f in binds/* ;do
# . \$f
# done
# fi
# command+=" -b /dev"
# command+=" -b /proc"
# ## uncomment the following line to have access to the home directory of termux
# #command+=" -b /data/data/com.termux/files/home:/root"
# ## uncomment the following line to mount /sdcard directly to /
# #command+=" -b /sdcard"
# command+=" -w /root"
# # command+=" /usr/bin/env -i"
# command+=" /usr/bin/env -i"
# command+=" HOME=/root"
# command+=" PATH=/usr/local/sbin:/usr/local/bin:/bin:/usr/bin:/sbin:/usr/sbin:/usr/games:/usr/local/games"
# command+=" TERM=\$TERM"
# command+=" LANG=C.UTF-8"
# command+=" apt update"
# com="\$@"
# if [ -z "\$1" ];then
# exec \$command
# else
# \$command -c "\$com"
# fi
# EOM

###echo "fixing shebang of $bin"
###termux-fix-shebang $bin
echo "making $bin executable"
chmod +x $bin
echo "You can now launch Ubuntu with the ./${bin} script"
echo "exec ${bin}"
sh ./${bin}