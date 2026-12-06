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
appIconPath=
scriptFileName=test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END

find /home/xbabu/Desktop/share/android/CommandClickAssets/image_compress/images/WALL_DIR -type f | sort | sed 's|/home/xbabu/Desktop/share/android/CommandClickAssets/image_compress/images/||'  | sed 's/\.jpg$//' | grep -v BUILDING_DIR | grep -v ANIMAL_DIR | sed 's/$/,/'\
|awk '{
		print "&target=`${WALL_PATH}`"
		print "&matcher=\x22==\x22"
		gsub(/,$/, "", $0)
		printf "&value=`%s`\n", $0
}' | sed 's|^|//|'

exit 0
# set -ue
finss	
aa=$(echo aa | sed 's////')
echo "${aa}"

exit 0
echo "aa---
bbb'--'cc
dd--ee\`----\`ff" | tr -d '\n' | awk '{
	gsub(/^[ \t]*/, "", $0)
	gsub(/[ \t]*$/, "", $0)
	rep = gensub(/([^\x27\x22\x60-])[-]+([^\x27\x22\x60-])/, "\\1SEPA\\2", "g", $0)
	print rep

}'
 # | sed "s/[^'][-]{1,100}[^']/SEPA/"

exit 0

cd $(dirname $0)
convert \( -size 1000x1000 gradient:blue-red \) \
 rounded_Src.png
 convert rounded_Src.png -crop 100x100+500+500 rcrop.jpg
# convert -size 1000x1000 -depth 8 'rgb:rounded_Src.png[100x100+100+100]' crop.png

exit 0
echo "" | base64 -d > aa.png
exit 0
readonly update_fannel_cmd=$(echo "
	source /etc/profile;
	source /home/cmdclick/.bash_profile; 
	send-broadcast 
		-a 'com.puutaro.commandclick.ubuntu_service.open_fannel' 
		-e \"fannel_dir_path=\${CUR_APP_DIR_PATH}\" 
		-e \"fannel_name=\${fannel_name}\"" \
	| awk '{
		gsub(/^[ \t]+/, "", $0)
		gsub(/[ \t]+$/, "", $0)
		printf "%s ", $0
	}'
)
echo "${update_fannel_cmd}"
exit 0
echo $((${RANDOM} %	10000 ))

exit 0
awk -v seed="${RANDOM}" 'BEGIN{srand(seed); print( int(rand() * 1000) )}' 
exit 0
bash /home/xbabu/Desktop/share/shell/cmdclick/android/test2.sh

exit 0

readonly ordinaly_exclude_con="$(\
	echo "/sys
		/dev
		/proc
		/data
		/mnt
		/host-rootfs
		/support
		/etc/mtab
		/storage
		/etc/profile.d/userland_profile.sh "\
	|awk '{ 
 		gsub(/^[ \t]+/, "", $0)
 		gsub(/[ \t]+$/, "", $0)
 		if(!$0) next
 		printf "--exclude=%s ", $0
 	}'\
)"
readonly extra_exclude_con=$(\
	echo "/var
		/root
		/usr/bin
		/usr/local
		/usr/include
		/usr/lib/git-core
		/usr/lib/systemd
		/usr/lib/python3.10
		/usr/lib/python3
		/usr/lib/aarch64-linux-gnu
		/usr/lib/gcc
		/usr/share"\
	|awk '{ 
		gsub(/^[ \t]+/, "", $0)
		gsub(/[ \t]+$/, "", $0)
		if(!$0) next
		print $0
	}'\
) 
awk \
	-v extra_exclude_con="${extra_exclude_con}" \
	-v ordinaly_exclude_con="${ordinaly_exclude_con}" \
	-v UBUNTU_BACKUP_TEMP_ROOTFS_DIR_PATH="\${UBUNTU_BACKUP_TEMP_ROOTFS_DIR_PATH}" \
	-v rootfs_name="rootfs.tar" \
	'BEGIN{
		len_extra_exclude_list = split(extra_exclude_con, extra_exclude_list, "\n")
		cd_cmd="cd /"
		for(k=1; k <= len_extra_exclude_list; k++){
			exclude_ops = ""
	 		for(i=1; i <= len_extra_exclude_list; i++){
	 			if(k == i) {
	 				continue
	 			}
	 			exclude_ops = sprintf( "%s --exclude=%s ", exclude_ops, extra_exclude_list[i])
	 		}
	 		# printf "extra_exclude_list: %s exclude_ops [%d] %s \n", extra_exclude_list[k], k, exclude_ops
	 		# continue
	 		dir_suffix = gensub("/", "___", "g", extra_exclude_list[k])
	 		make_dir_path = sprintf("%s/%s", UBUNTU_BACKUP_TEMP_ROOTFS_DIR_PATH, dir_suffix)
	 		gsub(/[/]+/, "/", make_dir_path)
	 		mkdir_cmd = sprintf("mkdir -p \x22%s\x22", make_dir_path)
	 		rootfs_path = sprintf("%s/%s", make_dir_path, rootfs_name)
	 		gsub(/[/]+/, "/", rootfs_path)
	 		tar_cmd_body = sprintf("sudo tar -cvpf \x22%s\x22", rootfs_path)
	 		total_exclude_con = sprintf("%s %s", ordinaly_exclude_con, exclude_ops)
	 		tar_ops = "--one-file-system "
	 		output_cmd = sprintf("echo \x22ok [%d/%d]\x22", k, len_extra_exclude_list)
	 		tar_cmd = sprintf("%s %s %s /", \
	 			tar_cmd_body, \
	 			total_exclude_con, \
	 			tar_ops\
	 		)
	 		pipe_cmd = "e=$?"
	 		printf "%s && %s && %s && %s || %s &\n", 
	 			cd_cmd,
	 			mkdir_cmd, 
	 			tar_cmd, 
	 			output_cmd,
	 			pipe_cmd
	 		if(\
	 			k % 5 == 0\
	 			&& k > 0 \
	 		){
	 			print "wait"
	 		}
		}
		print "wait"
	}'
	 # | rga --color ansi "usr___share"


exit 0
export val=aaa

bash "/home/xbabu/Desktop/share/shell/cmdclick/android/test2.sh"

exit 0

echo "https://github.com/puutaro/CommandClick-Linux/releases/download/v0.0.0/rootfs.tar.gz" \
| awk '{
	for(i = 0; i <= 20; i++){
		printf "\x22%s.%02d\x22,\n", $0,i
	}
}'   | xclip -selection c
con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo -n "${con}"  | xclip -selection c



exit 0

export title="Install.. Processing triggers for libc-bin (2.35-0ubuntu3.8) ...";\
export message="[15s] Q. What's aim of webview dialog?";\
awk \
	-v title="${title}" \
	-v message="${message}" \
	'function concat(val, val_name){
		if(val) {
			gsub(/[.]+$/, " ", val)
			output_con = output_con""val_name"="val"\n"
		}
	}
	BEGIN {
		output_con=""
		concat(help, "help")
		output_con = output_con"intentType=notification\n"
		concat(notificationType, "notificationType")
		concat(channelNum, "channelNum")
		concat(iconName, "iconName")
		concat(importance, "importance")
		concat(title, "title")
		concat(message, "message")
		concat(alertOnce, "alertOnce")
		concat(delete_key, "delete")
		concat(notificationStyle, "notificationStyle")
		concat(button, "button")
		gsub(",", "?", output_con)
		gsub(/[\n]+/, "\n", output_con)
		gsub(/\n/, ",\n", output_con)
		print output_con
	}'
exit 0
for i in $(seq 5)
do
	sleep 1 && echo aa
done

exit 0

for i in "${@}"
do
	sleep 1 && echo "${i}" &
done | sed 's/^/CC/'


exit 0
set -e
set -o pipefail

echo aa | grep fail | sed 's/^/RR/'

exit 0


cat "/home/xbabu/Desktop/share/android/fannels/cmdclickConfig/cmdclickConfigDir/action/settingEditOk/getDiffSettingVals.js" \
| awk  \
'BEGIN {
		# gsub(/\n/, "AAAA", con)
		# print con
		quote_char = ""
}{
	judge_line = gensub(/^[ \t]+/, "", "g",  $0)
	judge_line = gensub(/[ \t]+$/, "", "g",  judge_line)
	print judge_line
}'

exit 0
echo '
|$TERMINAL_DO="${terminalOff}"
        |$EDIT_EXECUTE="$editExecuteAlways"
        |$CMDCLICK_HISTORY_SWITCH="$HISTORY_SWITCH_DEFAULT_VALUE"
        |$CMDCLICK_URL_HISTOTY_OR_BUTTON_EXEC="$CMDCLICK_URL_HISTOTY_OR_BUTTON_EXEC_DEFAULT_VALUE"
        |$ON_ADBLOCK="$onAdBlockOn"
        |$ON_TERM_BACKEND_WHEN_START="$ON_TERM_BACKEND_WHEN_START_DEFAULT_VALUE"
        |$ON_TERM_VISIBLE_WHEN_KEYBOARD="$ON_TERM_VISIBLE_WHEN_KEYBOARD_DEFAULT_VALUE"
        |$ON_TERM_SHORT_WHEN_LOAD="$ON_TERM_SHORT_WHEN_LOAD_DEFAULT_VALUE"
        |$CMDCLICK_HOME_FANNELS_PATH=""
        |$CMDCLICK_TERMINAL_FONT_ZOOM="$CMDCLICK_TERMINAL_FONT_ZOOM_DEFAULT_VALUE"
        |$UBUNTU_SLEEP_DELAY_MIN_IN_SCREEN_OFF="20"
        |$TERMINAL_COLOR="$TERMINAL_COLOR_DEFAULT_VALUE"
        |$TERMINAL_FONT_COLOR="$TERMINAL_FONT_COLOR_DEFAULT_VALUE"
        |$PASS_CMDVARIABLE_EDIT="$PASS_CMDVARIABLE_EDIT_ON_VALUE"
        |$HIDE_SETTING_VARIABLES="$TERMINAL_DO"
        |$HIDE_SETTING_VARIABLES="$EDIT_EXECUTE"' \
| awk -F '=' '{
	gsub(/^[ \t]+/, "", $1)
	if(!$0) next
	sub(/^\|\$/, "", $1)
	print $1
}'

exit 0

echo "[err] SyntaxError: Unexpected token ')'" | sed -r "s/SyntaxError: Unexpected token '(.*)'/\1/"

exit 0
echo "!aa"

exit 0
playPath="/aa/bb/cc"
insertCon="$(basename "${playPath}")\t${playPath}"
uniqCon=$(\
  cat \
  	<(cat "/home/xbabu/Desktop/share/android/commandclick-repository/exp_fannel/icon_selectDir/state2/setVariableTypes.js")\
    <(echo -e "\n${insertCon}") \
)
sleep 0.1;
echo --
echo "${uniqCon}"
 # > "${cmdTtsPlayerPreviousTtsPlayListPath}"
echo --
exit 0
cat << <("/home/xbabu/Desktop/share/shell/cmdclick/android/test.sh")
exit 0

set -ue 
;;
;;
echo aaaa
;;
echo bbb
;;
exit 0
echo '
FileSystems.writeFile(
-            File(UsePath.cmdclickDefaultAppDirPath, "vfanenl_last.txt").absolutePath,
-            listOf(
-                "currentAppDirPath: ${currentAppDirPath}",
-                "currentFannelName: ${currentFannelName}",
-                "onShortcut: ${onShortcut}",
-                "currentFannelState: ${currentFannelState}",
-                "fannelStateRootTableFilePath: ${fannelStateRootTableFilePath}",
-                "fannelStateRooterMap: ${fannelStateRooterMap}",
-                "defaultSettingValFilePath: ${defaultSettingValFilePath}",
-                "settingVariablePath: ${settingVariablePath}",
-                "virtualFannelConListSrc: ${virtualFannelConList}",
-                "virtualFannelConList: ${CommandClickVariables.substituteVariableListFromHolder(
-                    virtualFannelConList,
-                    settingSectionStart,
-                    settingSectionEnd,
-                )}"
-            ).joinToString("\n\n")
-        )

' | awk '{
	sub(/^-[\t ]+/, "", $0)
	print $0
}'


exit 0
echo 'setVariableTypes="leftMenuListPath:DSL:BTN=${LIST_PATH}=${leftMenuListFilePath}|${BTN_CMD}=setf type=ListAdd suffix=.js dirPath=${01}!${BTN_LABEL}=ADD"
setVariableTypes="leftLongPressMenuListPath:DSL:BTN=${LIST_PATH}=${leftLongPressMenuListFilePath}|${BTN_CMD}=setf type=ListAdd suffix=.js dirPath=${01}!${BTN_LABEL}=ADD"
setVariableTypes="centerMenuListPath:DSL:BTN=${LIST_PATH}=${centerMenuListFilePath}|${BTN_CMD}=setf type=ListAdd suffix=.js dirPath=${01}!${BTN_LABEL}=ADD"
setVariableTypes="centerLongPressMenuListPath:DSL:BTN=${LIST_PATH}=${centerLongPressMenuListFilePath}|${BTN_CMD}=setf type=ListAdd suffix=.js dirPath=${01}!${BTN_LABEL}=ADD"
setVariableTypes="rightMenuListPath:DSL:BTN=${LIST_PATH}=${rightMenuListFilePath}|${BTN_CMD}=setf type=ListAdd suffix=.js dirPath=${01}!${BTN_LABEL}=ADD"
setVariableTypes="srcImageAnchorMenuListPath:DSL:BTN=${LIST_PATH}=${srcImageAnchorMenuListFilePath}|${BTN_CMD}=setf type=ListAdd suffix=.js dirPath=${01}!${BTN_LABEL}=ADD"
setVariableTypes="imageMenuListPath:DSL:BTN=${LIST_PATH}=${imageMenuListFilePath}|${BTN_CMD}=setf type=ListAdd suffix=.js dirPath=${01}!${BTN_LABEL}=ADD"
setVariableTypes="srcAnchorMenuListPath:DSL:BTN=${LIST_PATH}=${srcAnchorMenuListFilePath}|${BTN_CMD}=setf type=ListAdd suffix=.js dirPath=${01}!${BTN_LABEL}=ADD"' | \
sed 's/setVariableTypes=//' | \
sed 's/"//g' | \
sed -r 's/=(.*)/=\n\t\1,/' |\
sed -r 's/\|/\n\t\t\|/g'  |
sed -r 's/\!/\n\t\t\t\!/g' 
# sed -r 's/^([a-zA-Z0-9]=)(.*)/\1\n\t"\2"/'
exit 0

echo -e "aa\thttp://aa\nbb\thttps://bb\naaa\tfile://aaa" \
| awk '{
	if(\
		$0 !~ /\thttp/ \
		&& $0 !~ /\thttps/ \
	) next
	print $0
}'



exit 0
echo "JS_PATH
KILL,
USAGE,
NO_SCROLL_SAVE_URL,
QR_SCAN,
SHORTCUT,
TERMUX_SETUP,
CONFIG,
REFRESH_MONITOR,
SELECT_MONITOR,
RESTART_UBUNTU,
INSTALL_FANNEL,
EDIT_STARTUP,
JS_IMPORT,
ADD,
ADD_APP_DIR,
APP_DIR_MANAGER,
SIZING,
MENU,
SYNC,
GET_FILE,
GET_QR_CON,
FANNEL_REPO_SYNC,
EDIT,
WEB_SEARCH,
PAGE_SEARCH,
NORMAL,
OK," | tr '\n' ' ' 
exit 0
echos aa || echo ee
echo $?
echo aa
echo $?
exit 0
REPBASH_ARGS_CON="aa,bb"
echo ${REPBASH_ARGS_CON} | tr ',' '\n'
exit 0

exec bash /home/xbabu/Desktop/share/shell/cmdclick/android/test2.sh

export PATH="$PATH:/usr/local/bin/rbash"

rbash aa
# exec "$HOME/Desktop/share/android/cmds/rbash/rbash"

echo aaaa

exit 0

bash /home/xbabu/Desktop/share/shell/cmdclick/android/test2.sh

exit 0
echo_help(){
	awk 'BEGIN{
		print ""
		print "### rbash: replace variable"
		print ""
		print "# Format"
		print ""
		print "rbash \x24{replace target shell path} \x24{replace variable config js dir path}"
		print ""
	}'
	exit 0
}
LAUNCH_SHELL_PATH=""
case "${LAUNCH_SHELL_PATH}" in
	"-h"|"--help")
		echo_help
		;;
esac

exit 0
echo 000
echo "${0}"

exec echo aa
cat "${0}" | awk '{
 if(\
 $0 ~ "cat" \
 && $0 ~  "${0}}'" \
 ) next
 print "--"$0
}'

exit 0


echo 000
echo "${0}"
case "${0}" in
	"bash") exit 0
esac

bash /home/xbabu/Desktop/share/shell/cmdclick/android/test2.sh

echo after
exit 0

echo "
fannel/askGpt35.js
	modified:   fannel/clipFormatMaker.js
	deleted:    fannel/clipFormatMakerDir/README.md
	modified:   fannel/cmdBookmaker.js
	modified:   fannel/cmdGpt35.js
	modified:   fannel/cmdMusicPlayerUDir/README.md
	modified:   fannel/cmdYoutuberDir/README.md
	modified:   fannel/copyLink.js
	modified:   fannel/ctsvViewerDir/README.md
	modified:   fannel/displayHtmlSource.js
	modified:   fannel/fileManagerDir/README.md
	modified:   fannel/gCalendarFormatter.js
	modified:   fannel/ggleTranslator.js
	modified:   fannel/image2AsciiArtDir/README.md
	modified:   fannel/newsSpeecherDir/README.md
	modified:   fannel/ocrViewerDir/README.md
	modified:   fannel/pulseReceiver.js
	modified:   fannel/qrLReader.js
	modified:   fannel/selectMenu.js
	modified:   fannel/selectTyperDir/README.md
	modified:   fannel/shareImage.js
	modified:   fannel/siteSummary.js
	modified:   fannel/textToSpeech.js
	modified:   fannel/ttsPlayerDir/README.md
	modified:   fannel/txtPdfViewerDir/README.md
	modified:   fannel/urlIntender.js
	modified:   fannel/urlTrans.js
	modified:   fannel/webSearcher.js" | \
	awk '{
			sub(/modified:|deleted:/, "", $0)
		sub(/^[ \t]*/, "", $0)
		print $0
	}'| tr "\n" " "
exit 0
echo -e "aa/bb/cc/dd\naa/bb/cc/dd\naa/bb/cc/dd" | sed -r 's/^(aa\/bb\/[^/]+).*/\1/g'

exit 0
curl -POST -i  -d "GET_FILE_LIST &&& /storage/emulated/0/Music/duo/DUO 復習用" 192.168.0.2:10301
exit 0
val=$(curl -POST  -d "GET_FILE_LIST &&& /storage/emulated/0/Music/duo/DUO 復習用" 192.168.0.2:10301)
echo "${#val}"

exit 0

curl -s -X POST -d "qrReader.js" 192.168.0.2:10301

exit 0
for i in $(seq 1 100)
do
	curl -s -X POST -d "## ${i} $(date)" 192.168.0.2:10301 &
done
echo ""


exit 0

ps aux \
		| awk '{
			if($0 ~ "awk ") next
			# i($0 !~ "filebrowser --address") next
			print $0
		}'
exit 0
ps aux \
			| awk \
				-v NOTI_ORDINALY_UPDATE_SHELL_PATH="/aaa/ttt" \
			'{
				if($0 ~ "awk ") next
				if($0 !~ NOTI_ORDINALY_UPDATE_SHELL_PATH) next
				print $0
			}'

exit 0
awk 'BEGIN{
	for(i=0; i<1000; i++){
		rnd = int(rand() * 10000)
		print "testVariable"rnd"="
		print "\t\x22${selectTyperLibsDirPath}/sendTabKeyAction"rnd".js\x22"
	}
}' > /home/xbabu/Desktop/share/shell/cmdclick/android/repTest.sh

exit 0

function echo_date(){
	date '+%M%S' \
		| awk '{
			sec = $0 % 100
			print sec
			min = int($0 / 100)
			print min
			min_sec = min * 60
			print min_sec + sec
		}' 
}
echo_date

exit 0
android_dir="/home/xbabu/Desktop/share/shell/cmdclick/android"
hash_src_path="${android_dir}/hashset_src.txt"
hash_out_path="${android_dir}/hashset_out.txt"
cat "${hash_src_path}" \
| awk 'BEGIN{
	print "hashSetOf<String>("
}{
	gsub("\\$", "${\x27$\x27}", $0)
	print "\t\x22"$0"\x22,"
} END {
	print ")"
}' \
> "${hash_out_path}"

exit 0
echo '`COPY`, `SEARCH`, `BACK`, `WHEEL`, `HISTORY`, `OVERFLOW`, `CANCEL`, `FILE`, `OK`, `PUZZLE`, `TERMINAL`, `DOWN`, `REFLESH`, `EDIT`, `SET`_`UP`, `SHORTCUT`, `FOLDA`, `SETTING`, `PLUS`, `SUPPORT`, `PLAY`, `SHARE`, `LAUNCH`, `UPDATE`, `INFO`, `ABOUT`, `DOWNLOAD`' | tr '[:upper:]' '[:lower:]'

echo "aa|aa" | awk '{
	gsub("\\|", "", $0)
	print $0
}'
exit 0
echo_val_name(){
	echo "${!1@}"
}


val="a"
echo_val_name "${val}"

exit 0

echo "aa::bb(){--" | awk '{
	gsub(/[^a-zA-Z0-9 _=\?\!\#\&\(\)\-]/, "", $0)
	print $0
}'

exit 0
val="---a,\"-a\""
echo "${val//[\"\,]/AAA}"

exit 0
bash "/home/xbabu/Desktop/share/shell/cmdclick/android/tet2.sh"

exit 0
awk \
		-v in_con="$(echo -e " key1=bb,key4=\"aa4, bb4,cc4 \", key3=\"aa,bb\",key2=cc,=aa,toLang=ja")" \
		'
		function comma_comp_in_double_quote(input){
			in_con_array_char_len = split(input , in_con_char_array, "" )
			double_quote_count = 0
			for(i=1;i<=in_con_array_char_len;i++){
					char = in_con_char_array[i]
					if(char == "\x22") double_quote_count++
					if(\
						double_quote_count > 0\
						&& char == "," \
					) in_con_char_array[i] = comma_comp_string
					if(\
						double_quote_count % 2 == 0\
					) double_quote_count = 0
			}
			update_in_con = ""
			for(i=1;i<=in_con_array_char_len;i++){
				update_in_con = update_in_con""in_con_char_array[i]
			}
			gsub("\x22", "", update_in_con)
			gsub(/,,*/, ",", update_in_con)
			return update_in_con
		}
		function make_tsv(input){
			out_con = ""
			arg_num = split(input , arg_array, "," )
			for(i=1; i<=arg_num; i++){
				arg = arg_array[i]
				sub("=", "\t", arg)
				out_con = "\n"out_con"\n"arg
			}
			gsub("\\${00}", APP_ROOT_PATH, slice_con)
			sub(/^\n\n*/, "", out_con)
			sub(/^ /, "", out_con)
			gsub(/\n */, "\n", out_con)
			gsub(comma_comp_string, ",", out_con)
			return out_con
		}
		BEGIN {
			comma_comp_string = "CMDCLICK_COMMA"
			double_quote_comp_string = "CMDCLICK_DOUBLE_QUOTE"
			update_in_con = comma_comp_in_double_quote(in_con)
			print make_tsv(update_in_con)
		}'



exit 0
awk \
		-v in_con="$(echo -e "aa=bb\tbb=cc=aa")" \
		'
		BEGIN {
			print split(in_con , arg_array, "" )
			print arg_array[1]","arg_array[2]","arg_array[3]
			exit 
			out_con = ""
			arg_num = split(in_con , arg_array, "\t" )
			for(i=1; i<=arg_num; i++){
				arg = arg_array[i]
				sub("=", "\t", arg)
				out_con = "\n"out_con"\n"arg
			}
			gsub("\\${00}", APP_ROOT_PATH, slice_con)
			sub(/^\n\n*/, "", out_con)
			print out_con
		}'


exit 0
val="aaDir"

echo ${val%Dir}


exit 0

awk \
		-v in_con="$(echo -e "aa=bb\tbb=cc=aa")" \
		'
		BEGIN {
			out_con = ""
			arg_num = split(in_con , arg_array, "\t" )
			for(i=1; i<=arg_num; i++){
				arg = arg_array[i]
				sub("=", "\t", arg)
				out_con = "\n"out_con"\n"arg
			}
			sub(/^\n\n*/, "", out_con)
			print out_con
		}'

exit 0
cat /home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/fannel/speech_src_output.txt \
 | awk \
	-v NEWS_SPEECHER_SHELL_TEMP_SRC_DIR_PATH="${NEWS_SPEECHER_SHELL_TEMP_SRC_DIR_PATH}" \
'BEGIN {
	times = 1
}
{

	print $0
	gsub("\t", " ", $0)
	array_length = split( $0 , line_array, " " )
	summary = ""
	for(i=2; i<=array_length; i++){
		summary = summary + line_array[i]
	}
	con = line_array[1]"\t"summary
	gsub("\x27", "`", con)
	if(!con) next
	print "echo \x27"con"\x27 > " NEWS_SPEECHER_SHELL_TEMP_SRC_DIR_PATH"/"times".txt &"
	times++
}
END {
	print "wait"
}'

exit 0
# newspaper3k
# pip3 install libretranslate

# date '+%Y%m%d%H%M%S'

# exit 0
echo "get data"
readonly con="$(python "${HOME}/Desktop/share/shell/cmdclick/android/python/summry.py")"
echo "get data ok"
output_txt="${HOME}/Desktop/share/shell/cmdclick/android/python/output.txt"
echo "${con}"
echo "${con}" > "${HOME}/Desktop/share/shell/cmdclick/android/python/output.txt"
trans en:ja "file://${output_txt}"

exit 0

echo "COPY, SEARCH, BACK, WHEEL, HISTORY, OVERFLOW, CANCEL, FILE, OK, PUZZLE, TERMINAL, DOWN, REFLESH, EDIT, SET_UP, SHORTCUT, FOLDA, SETTING, PLUS, SUPPORT, PLAY, SHARE, LAUNCH, UPDATE, INFO, ABOUT
" | awk '{ 
		replace_str = gensub(/([a-zA-Z]{1,})/, "\x60\\1\x60", "g", $0)  
		print replace_str
	}'


exit 0
UBUNTU_PC_PULSE_SET_SERVER_PORT=1002200
make_exec_pulse_setup_con(){
	local cur_retry_times=${1}
	local retry_times=5
	cat <<- EOF
	shellCon="\$(echo 'echo '\${RANDOM}'')"
	case "\${shellCon}" in
	"") ;;
	*)	
		echo "UBUNTU_PC_PULSE_SET_SERVER_PORT ${UBUNTU_PC_PULSE_SET_SERVER_PORT}"
		sh -c "\${shellCon}"
		exit 0
		;;
	esac
	echo  "[${cur_retry_times}/${retry_times}] re-try pulseaudio --start"
	EOF
}

# exec_pulse_setup_con="$(make_exec_pulse_setup_con 1)"
# echo "${exec_pulse_setup_con}"
# echo ---
# bash -c "${exec_pulse_setup_con}"
# exit 0
val=$(\
cat <<- EOF
	$(make_exec_pulse_setup_con 1)
	$(make_exec_pulse_setup_con 2)
EOF
)
bash -c "${val}"
exit 0
val=$(\
	awk -v exec_pulse_setup_con=$(make_exec_pulse_setup_con 1 | sed "s/\'/\\\\x27/g") \
	'BEGIN {
		for(i=1; i++; i<=2){
				print exec_pulse_setup_con
		}
	}'
)

echo "${val}"
exit 0
bash -c "${val}"


exit 0
[ -x "/proc/76435" ]   \
|| echo ari

exit 0
kill  74252
aa=$?
echo "${aa}"

exit 0
aa=$(EAA AF || e=$?)
echo bb

exit 0

ls_cmd_fun(){
	grep_cmd="ps aux"
	${grep_cmd} | grep ps
}
ls_cmd_fun
exit 0
echo -e "aa\tbb\ncc\tdd" \
	| awk \
	'{
		if(\
			$0 ~ "aa"\
			&& $0 ~ "dd" \
		) print $0
	}' 

exit 0


time awk -v val="aa\tbb" '
BEGIN{
	ind=index(val, "aa");
	val_sub=substr(val, ind, length(val));
	sub(/.*\t/, "", val_sub);
	print val_sub
}'

exit 0

trap "echo end" TERM
trap "echo term" SIGKILL

while :
do 
	sleep 1
	echo aa
done

exit 1
val="aaa!"
echo "${val//\!/con}"
exit 0


echo -e "WAIT_QUIZ_TSV_NAME\twait_quiz.tsv" | awk \
		-F $'\t' \
		-v wait_quiz_tsv_key="WAIT_QUIZ_TSV_NAME" \
	 '{
	 	print $1
	 	if($1 == wait_quiz_tsv_key) print $2
	 }'
exit 0
awk 'BEGIN {srand('"$RANDOM"');r_src=int(rand() * 100000); print int(r_src / 200) }'


exit 0

echo "aaa
bb
cc" | sed -n '2p'

exit 0

set -e

con=$(\
		cat  \
		 "/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/fannel/cmdYoutuberUDir/settingVariables/replaceVariablesTable.tsv"\
)
echo "${con}" | wc -l

# time echo "${con}" | grep cmdTubePlayerShellNotiShellDirPath | cut -f 2
# exit 0
time /home/xbabu/Desktop/share/android/CommandClick/app/src/main/assets/ubuntu_setup/support/get_rvar \
	"${con}" \
	cmdTubePlayerShellNotiShellDirPath
exit 0
set -e
val=()
val[0]="aa"
val[1]="bb"

echo "${#val[@]}"
echo "${val[@]}"
exit 0

exit 0
/home/xbabu/Desktop/share/android/CommandClick/app/src/main/assets/ubuntu_setup/support/get_rvar "cmdTubePlayerInstallingFilePath" -h
exit 0

echo '
CHANNEL_NUM=""
ICON_NAME=""
IMPORTANCE=""
TITLE=""
MESSAGE=""
DELETE=""
STYLE=""
BUTTONS=""
' | awk '{
	# gsub(/\x22/, "", $0)
	line = gensub(/(.*)=\x22\x22/, "echo \x22\\1: ${\\1}\x22", "g", $0)
	print line
}'


exit 0

tput cols
exit 0

aa="aa!a!a" 
echo "${aa//!/$'\t'}"


exit 0

exitShellPath="${HOME}/aaa/bbb"
echo ${exitShellPath//\//\\\/}

exit 0
current_app_dir_path=$(cd .. ; pwd)
echo ${current_app_dir_path}
exit 0
echo '"enter"
            "down"
            "up"
            "left"
            "right"
            "pageDown"
            "pageUp"
            "esc"
            "home"
            "end"
            "backspace"
            "space"
' | awk '{
	gsub("\x22", "", $0)
	gsub(/^  */, "", $0)
	print "`"$0"`"
}' | tr '\n' ',' | sed 's/\,/ \,/g'

exit 0
### Please write bellow with shell script

echo '
`copy` | copy icon |  
| `search` | serch icon |  
| `wheel` | Dismiss in click and long press |  
| `history` | Dismiss in click and long press |  
| `oeverflow` | Dismiss in click and long press |  
| `cancel` | Dismiss in click and long press |  
| `file` | Dismiss in click and long press |  
| `ok` | Dismiss in click and long press |  
| `puzzle` | Dismiss in click and long press |  
| `terminal` | Dismiss in click and long press |  
| `down` | Dismiss in click and long press |  
| `reflesh` | Dismiss in click and long press |  
| `edit` | Dismiss in click and long press |  
| `setup` | Dismiss in click and long press |  
| `shortcut` | Dismiss in click and long press |  
| `folda` | Dismiss in click and long press |  
| `setting` | Dismiss in click and long press |  
| `plus` | Dismiss in click and long press |  
| `support` | Dismiss in click and long press |  
| `play` | Dismiss in click and long press |  
| `share` | Dismiss in click and long press |  
| `launch` | Dismiss in click and long press |  
| `update` | Dismiss in click and long press |  

' | awk '{
	gsub(/[\|\`]/, "", $0)
	sub(/^ */, "", $0)
	sub(/ .*/, "", $0)
	print $0
}' | tr "\n" " " | sed 's/ /, /g'



exit 0
echo "

* [Argument](#argument)
  * [urlStr](#urlStr)
  * [currentFannelPath](#currentFannelPath)
  * [menuMapStrListStr](#menuMapStrListStr)
    * [Example](#example) 
  * [longPressMenuMapListStr](#longPressMenuMapListStr)
    * [Example](#example) 
" | awk '{
	gsub(/[\[\]\(\)\*]/, "", $0)
	gsub(/#.*/, "", $0)
	print $0
}'

exec bash "/home/xbabu/Desktop/share/shell/cmdclick/android/arg.sh" "aa" "bb"
exit 0
for i in $(seq 5)
do
	shellCon="$(curl 127.0.0.1:10081)"
	case "${shellCon}" in
		"") ;;
		*)	break
			;;
	esac
	echo  "[$i] re-try pulseaudio"
	sleep 1
done
echo finish


exit 0
PORT=1500

function response() {
  # HTTPプロトコルのバージョン，ステータスコード，ステータスメッセージ
  echo "HTTP/1.0 200 OK"
  # レスポンスヘッダー
  echo "Content-Type: text/plain"
  echo ""
  # レスポンスボディ
  echo "Hello, World"
}

# main
# ctrl+cで無限ループを抜けれるようにする
trap exit INT
# 無限ループでリクエストを受け取る
while true; do
  response | nc -l 1500 -w 2 
done


exit 0

bash -c "$@"

exit 0

make_package_list(){
	local packages="${1:-}"
	awk \
		-v packages="${packages}" \
		'
		BEGIN {
			gsub(/[ \t]/, "", packages)
			gsub(/\n/, " ", packages)
			sub(/^ /, "", packages)
			print packages
	}'
}



list=$(make_package_list "
		colorized-logs
		espeak
		python3-pip
		ttttaat
		")
awk -v list="${list}" '
 BEGIN {
 	gsub(" ", "| grep -v ", list)
 	gsub(/\t\t*$/, "", list)
 	gsub(/  *$/, "", list)
 	gsub(/\| grep -v$/, "", list)
 	print "apt list --installed | grep -v "list
 }
'
exit 0
for p in ${list}
do
	echo $p
done


exit 0

require_packge="
		colorized-logs
		espeak
		python3-pip
		"
		awk \
			-v require_packge="${require_packge}" \
			'
			BEGIN {
				gsub(/[\s\t]/, "", require_packge)
				gsub(/\n/, " ", require_packge)
				print require_packge
		}'
exit 0

apt_install(){
	local package="${1:-}"
	local no_sudo="${2:-}"
	case "${package}" in
		"") return
		;;
	esac
	local is_installed=$(\
		apt list --installed \
		| grep "${package}" \
	)
	case "${is_installed}" in
		"") ;;
		*)
			echo "installed: ${package}"
			return
			;;
	esac
	echo "installing.. ${package}"
	local install_cmd="apt-get install -y ${package}"
	case "${no_sudo}" in
		"")
			;;
		*)
			install_cmd="sudo ${install_cmd}"
			;;
	esac
	${install_cmd}
}

exit 0


sudo tar \
	-cvpzf rootfs.tar.gz \
	--exclude=/backup.tar.gz \
	--exclude=/storage \
	--one-file-system / 


exit 0


cmdclickSpace="cmdclickSpace"
fannelDir="/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/fannel"
BACKSPACE=$(echo x | tr 'x' '\b')
cat "${fannelDir}/ansi2html.txt" | \
ansi2txt \
> "${fannelDir}/convertAnsi2html.txt"
echo "${fannelDir}/convertAnsi2html.txt"

# sed \
# 	-re 's/([a-zA-Z0-9_-]*@localhost)/\n\1/g' \
# 	-e "s/.$BACKSPACE/]]]/g" |\
# awk '{
# 		gsub(/\x5d\x5d\x5d*/, "\n", $0)
# 		print $0
# }' |\
# sed \
# 	-e "s/.$BACKSPACE//g" \

# sed -e "s/.$BACKSPACE/ /g"
# sed -e 's/\^\[\[2J//g' \
#     -e 's/\^\[\[H//g' \
#     -e 's/\^\[\[[[:digit:]]*;[[:digit:]]*H/@    /g' -e 'y/@/\n/' \
#     -e 's/\^\[\[K//g' \
#     -e 's/\^M//g' > "${fannelDir}/convertAnsi2html.txt"

exit 0
foo=aaa
echo ${!foo@}
exit 0
function saaa(){
	echo $FUNCNAME
}

saaa

exit 0


path="/home/xbabu/Desktop/share/android/CommandClick/app/src/main/jniLibs/arm64-v8a"
echo $(cd "${path}"; pwd)
pwd


exit 0
bind '"\e[0n": "ls -l"'; printf '\e[5n'

exit 0

PID=$$
echo ${PID}
read -n1 input
echo "### ${input}"
echo "### ${input}"
kill -9 ${PID}

exit 0

sleep 30
echo $PID


exit 0
envFile="/home/haumi/デスクトップ/share/UserLandSupp/rootfs-gen/env.txt"
envCon=$(\
		cat "${envFile}" \
		| awk '{
			print "export "$0
		}'\
	)
sleep 0.5
echo "${envCon}" > "${envFile}"



exit 0

sleep 30 &
sleep_pid=$?
echo "${sleep_pid}"
sleep 2
kill "${sleep_pid}"

exit 0

env TEST1="test" echo $TEST1

exit 0
cur_dir="${HOME}/Desktop/share/android/CommandClick"

old_shiban="#!/data/data/tech.ula/files/support/busybox sh"
new_shiban="#!/data/data/com.puutaro.commandclick/files/support/busybox sh"

rep_script=$(\
	grep -rl ''${old_shiban}'' "${cur_dir}" \
	| awk \
	-v old_shiban="${old_shiban//\//\\\\\/}" \
	-v new_shiban="${new_shiban//\//\\\\\/}" \
	'{
		print "sed \x27s/"old_shiban"/"new_shiban"/\x27 -i \x22"$0"\x22"
	}'\
)
bash -c "${rep_script}"
# '${old_shiban//\//\\\/}'/'${new_shiban//\//\\\/}'



exit 0



cat "/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/fannel/txtPdfViewerDir/txtPdfViewer.md" \
 | awk '{
 	sub(/^[ \t]*/, "", $0)
 	sub("\\*", "###", $0)
 	sub("->", "", $0)
 	sub("^ ", "", $0)
 	print $0
 }'



exit 0

cat "/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/fannel/cmdBookmakerDir/settingVariables/hideSettingVariables.js" \
| tr -d '\n' \
| tr ',' '\n' \
| awk '{
	gsub(/\t/, "", $0)
	gsub(/  */, " ", $0)
	gsub("\x22", "", $0)
	gsub(",", "", $0)
	if(!$0) next
	if($0 ~ /^\/\//) next
	print "hideSettingVariables=\x22"$0"\x22"
}'

exit 0
cat "/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/fannel/cmdBookmakerDir/settingVariables/setVariableTypes.js" \
| tr -d '\n' \
| tr ',' '\n' \
| awk '{
	gsub(/\t/, "", $0)
	gsub(/  */, " ", $0)
	gsub("\x22", "", $0)
	gsub(",", "", $0)
	if(!$0) next
	if($0 ~ /^\/\//) next
	print "setVariableTypes=\x22"$0"\x22"
}'


exit 0
cat "/home/xbabu/Desktop/share/shell/os_goods/commandclick-repository/fannel/cmdBookmakerDir/settingVariables/setReplaceVariables.js" \
| awk '{
	gsub("\x22", "", $0)
	gsub(",", "", $0)
	if(!$0) next
	if($0 ~ /^\/\//) next
	print "setReplaceVariables=\x22"$0"\x22"
}'


exit 0
echo '[ {
    "id": 0,
    "tag": "termuxMpv.1689304784.726262",
    "key": "0|com.termux.api|0|termuxMpv.1689304784.726262|10211",
    "group": "termux-mpv",
    "packageName": "com.termux.api",
    "title": "watch?v=y4o9wS1TVQA",
    "content": "None, None",
    "when": "2023-07-14 12:19:49"
  },
  {
    "id": 26,
    "tag": "",
    "key": "-1|android|26|null|1000",
    "group": "",
    "packageName": "android",
    "title": "USBデバッグが接続されました",
    "content": "タップして USB デバッグを無効にし ます。",
    "when": "1970-01-01 09:00:00"
  },
  {
    "id": 1337,
    "tag": "",
    "key": "0|com.termux|1337|null|10211",
    "group": "",
    "packageName": "com.termux",
    "title": "Termux",
    "content": "1 session, 2 tasks",
    "when": "2023-07-14 12:19:43"
  },
  {
    "id": 32,
    "tag": "",
    "key": "-1|android|32|null|1000",
    "group": "",
    "packageName": "android",
    "title": "この端末を USB で充電",
    "content": "タップしてその他のオプションを表示します。",
    "when": "1970-01-01 09:00:00"
  }
]' | awk '{
	if(\
		$0 !~ "tag" || $0 !~ "termuxMpv"\
	) next
	gsub("\x22", "", $0)
	sub(" tag:", "", $0)
	gsub(",", "", $0)
	sub("^  *", "", $0)
	print $0
}'


exit 0

echo "[1]     :desk: 2023/07/13/1005: add desc menu to fannel repository manager
[1]     :desk: 2023/07/13/1349: update about startupScript
[1]     ../old_CommandClick/2023/07/13/1349/buckup_merge/buckup_merge_list.txt.difbk.gz
[2]     :desk: 2023/07/12/2348: long press menu implement
[2]     ../old_CommandClick/2023/07/12/2348/buckup_merge/buckup_merge_list.txt.difbk.gz
[3]     :desk: 2023/07/11/1208: hidden setting variable implement
[3]     :desk: 2023/07/11/1329: enable file path specify about ignorePaths
[3]     :desk: 2023/07/11/2328: change setting variable name and hideVariable setting implement
[3]     ../old_CommandClick/2023/07/11/2328/buckup_merge/buckup_merge_list.txt.difbk.gz
[4]     :desk: 2023/07/10/0025: vatual set currentAppDirPath, currntScriptName, FannelDirName for ormDialogForListIndexOrButton
[4]     :desk: 2023/07/10/1436: add textView label component in edit
[4]     ../old_CommandClick/2023/07/10/1436/buckup_merge/buckup_merge_list.txt.difbk.gz
[5]     :desk: 2023/07/09/0250: setting add homeFannelUrls and dragSortListView
[5]     :desk: 2023/07/09/1550: enforce jsGridDialog
[5]     :desk: 2023/07/09/2214: implement read form file in setting
[5]     :desk: 2023/07/09/2344: file path enable setVariable and setReplaceVariable
[5]     ../old_CommandClick/2023/07/09/2344/buckup_merge/buckup_merge_list.txt.difbk.gz
[6]     :desk: 2023/07/08/1406: dragSrotListViewProducer implement
[6]     ../old_CommandClick/2023/07/08/1406/buckup_merge/buckup_merge_list.txt.difbk.gz
[7]     :desk: 2023/07/06/0104: modify config set variable type
[7]     :desk: 2023/07/06/1806: [TEMP] apply edit revo to jsDialog listIndex
[7]     :desk: 2023/07/06/1850: add no use variable type remove process in edit
[7]     ../old_CommandClick/2023/07/06/1850/buckup_merge/buckup_merge_list.txt.difbk.gz
[8]     :desk: 2023/07/05/1341: add cb txt hl lc to edit
[8]     :desk: 2023/07/05/2226: [TEMP] add all editcomponent
[8]     :desk: 2023/07/05/2316: add listindex component to edit" \
| awk '{
	gsub(/\[[0-9]\]/, "", $0)
	gsub(/\:.*\:/, "", $0)
	gsub(/^\s\s*/, "", $0)
	gsub(/^\.\..*/, "", $0)
	if(!$0) next
	print "- "$0
}' | tac


exit 0
input="/home/xbabu/Desktop/share/haumi-gp/erma-haumi/書類/トップゲート/入社書類一式_2019（扶養なし）/10.マイナンバー提出のお願い.pdf"
# "/home/xbabu/Desktop/share/haumi-gp/erma-haumi/書類/トップゲート/入社書類一式_2019（扶養なし）/3.身元保証書.pdf"
outDir="/home/xbabu/d_package/pdf2txt"
outPath="${outDir}/text.txt"
pdftotext "${input}" "${outDir}/text.txt"
wait
cat "${outPath}"
exit 0
logPath="/home/xbabu/Desktop/share/shell/cmdclick/android/playLogMusic"

cat "${logPath}" \
	| awk '
	BEGIN {
		datetimePrefix = "## "
		datetimeColumen = ""
		httpRegex = "^Playing:"
	}
	{
		if(\
			$0 ~ "^"datetimePrefix\
		) datetimeColumen = $0
		if($0 !~ httpRegex) next
		if(!datetimeColumen) next
		sub(httpRegex, "", $0)
		sub("^  *", "", $0)
		if(!$0) next
		print datetimeColumen"\t"$0
	}'


exit 0


echo aa > sample.txt
convert  text:<(echo aa) -trim text.jpeg
convert -resize 5000% text.jpeg output_image.jpeg
jp2a -f -i  output_image.jpeg \
	| sed -r 's/(.)/\1,/g' \
	| sed 's/\,$//' \
	> sample.csv



exit 0
 
old_ifs="${IFS}"
IFS=$'\t'
val=$(echo -e "aa\tbb"); 
vall=($(echo "${val}"));
echo "${vall[0]}"
IFS="${old_ifs}"

exit 0
readonly BEARER_TOKEN="AAAAAAAAAAAAAAAAAAAAAFijlQEAAAAAHGC8DSURO9SXWq61zaY5DzEJF3Q%3Dup7ocC4heLB6L3hMw0IvZKWOoNcpMp4eYTSDIQ689JiBSzFfXL"

curl -G \
	"https://api.twitter.com/2/tweets/search/recent?query=android&tweet.fields=attachments,author_id,created_at,public_metrics,source" \
	--header 'Authorization: Bearer '${BEARER_TOKEN}''


exit 0
curl -G \
	"https://api.twitter.com/2/tweets/search/recent" \
	--data-urlencode "query=減税  -is:retweet" \
	--data-urlencode "tweet.fields=attachments,author_id,created_at,public_metrics,source" \
	--header 'Authorization: Bearer '${BEARER_TOKEN}''

exit 0
while true; do sleep 1 ;echo aa; done