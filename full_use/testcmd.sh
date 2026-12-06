#!/bin/bash

sleep 3
    yomel \
        --log \
        stage "focus browser" \
        -cmd wmctrl \
        --optID i \
        --optActive a \
        --arg "$(
            yomel \
                --log \
                title "get window id" \
                stage "show window class list" \
                -cmd wmctrl \
                --optAddClassName x \
                --optWindowList l \
                stage "grep by window class name" \
                -cmd grep \
                --argClassName "google-chrome.Google-chrome" \
                stage "get recent window from window list" \
                -cmd tail \
                --optLast1 1 \
                stage "get only first widindow id row" \
                -cmd awk \
                --argFirstRow --s '{print $1}'
        )"

exit 0
xrandr \
    | awk '{
        if($0 !~ /\*/) next
        gsub(/x/, " ", $1)
        print $1
        exit
    }'
exit 0
echo "Screen 0: minimum 320 x 200, current 1920 x 1080, maximum 16384 x 16384
HDMI-A-0 disconnected primary 1920x1080+0+0 (normal left inverted right x axis y axis) 0mm x 0mm
DisplayPort-0 disconnected (normal left inverted right x axis y axis)
DisplayPort-1 connected 1920x1080+0+0 (normal left inverted right x axis y axis) 271mm x 203mm
   2200x1650     38.00 +
   1920x1200     38.00  
   1920x1080     37.98* 
   1680x1050     38.00  
   1280x1024     38.00  
   1440x900      38.00  
   1280x960      38.03  
   1280x800      38.00  
   1280x720      38.00  
   1024x768      38.02  
   800x600       38.00  
   640x480       38.00  
DisplayPort-2 disconnected (normal left inverted right x axis y axis)
DisplayPort-3 disconnected (normal left inverted right x axis y axis)
DisplayPort-4 disconnected (normal left inverted right x axis y axis)
DisplayPort-5 disconnected (normal left inverted right x axis y axis)
  1920x1080 (0x5a) 148.500MHz +HSync +VSync
        h: width  1920 start 2008 end 2052 total 2200 skew    0 clock  67.50KHz
        v: height 1080 start 1084 end 1089 total 1125           clock  60.00Hz
    "| awk '{
        if($0 !~ /\*/) next
        gsub(/x/, " ", $1)
        print $1
    }'
    exit 0
echo "Screen 0: minimum 320 x 200, current 1920 x 1080, maximum 16384 x 16384
HDMI-A-0 disconnected primary 1920x1080+0+0 (normal left inverted right x axis y axis) 0mm x 0mm
DisplayPort-0 disconnected (normal left inverted right x axis y axis)
DisplayPort-1 connected 1920x1080+0+0 (normal left inverted right x axis y axis) 271mm x 203mm
   2200x1650     38.00 +
   1920x1200     38.00  
   1920x1080     37.98* 
   1680x1050     38.00  
   1280x1024     38.00  
   1440x900      38.00  
   1280x960      38.03  
   1280x800      38.00  
   1280x720      38.00  
   1024x768      38.02  
   800x600       38.00  
   640x480       38.00  
DisplayPort-2 disconnected (normal left inverted right x axis y axis)
DisplayPort-3 disconnected (normal left inverted right x axis y axis)
DisplayPort-4 disconnected (normal left inverted right x axis y axis)
DisplayPort-5 disconnected (normal left inverted right x axis y axis)
  1920x1080 (0x5a) 148.500MHz +HSync +VSync
        h: width  1920 start 2008 end 2052 total 2200 skew    0 clock  67.50KHz
        v: height 1080 start 1084 end 1089 total 1125           clock  60.00Hz
"\
    | awk '{
        if (\
            $0 ~ /primary/ \
            && $0 !~ /disconnected/ \
            && is_primary != 1 \
        ){
            print $0
            is_primary = 1
        }
        if( is_primary != 1 ) next
        if($0 !~ /^ /) next
        line  = $0
        gsub(/^[ \t]+/, "", line)
        gsub(/[ \t]+$/, "", line)
        if(line !~ /^[0-9]/) next
        if(line !~ /\*/) next
        gsub(/[ ].*/, "", line)
        gsub(/x/, " ", line)
        print line
    }'
exit 0
arg=${@}
awk -v args="${arg}" '
BEGIN{
    print args
}
'
exit 0
printf "\x1b[1;38;2;55;255;255maaa\x1b[1;38;2;55;255;55mbb\x1b[0maaa \x1b[0m"
exit 0
awk '
BEGIN {
# ANSIエスケープコードを定義
    AAA = "\033[31m"    # AAAの開始
  BBB = "\033[36m"    # BBBの開始
  CCC = "\033[0m"   # 色をCCC

  # printfで色付きテキストを表示
  printf "%sあああ　%sえええ%s　ううう%s\n", AAA, BBB, CCC, CCC
  fflush()  # バッファをフラッシュ
  # # ANSIエスケープコードを定義
  # AAA = "\033[31m"   # AAAの開始
  # BBB = "\033[36m"   # BBBの開始
  # CCC = "\033[0m" # 色をCCC
  print "\x1b[1;38;2;55;255;255maaa\x1b[1;38;2;55;255;55mbb\x1b[0maaa \x1b[0m"

# 033[38;2;255;255;255m033[48;2;17;184;18m
  # # printfで色付きテキストを表示
  # printf "%sあああ　%sえええ%s　ううう%s\n", AAA, BBB, CCC, CCC
}

'
exit 0
awk '
 # function hex_to_rgb(hex, r, g, b) {
 #    hex = substr(hex, 2) # '#'を削除
 #    r = strtonum("0x" substr(hex, 1, 2))
 #    g = strtonum("0x" substr(hex, 3, 2))
 #    b = strtonum("0x" substr(hex, 5, 2))
 #    return r, g, b
 #  }
function to_ansi_color(hex_color){
  # "#4caf50"  # 色を指定
  text = "colored text" # 表示するテキスト

  # 16進数カラーコードをrgbに変換する関数
 

    hex = substr(hex_color, 2) # '#'を削除
    r = strtonum("0x" substr(hex, 1, 2))
    g = strtonum("0x" substr(hex, 3, 2))
    b = strtonum("0x" substr(hex, 5, 2))
  # 16進数カラーコードをrgbに変換
  # hex_to_rgb(hex_color, r, g, b)

  # ansiエスケープコードを生成して表示
  return sprintf( "\033[1;38;2;%d;%d;%dm%s\033[0m", r, g, b, text)
}
BEGIN{
    print to_ansi_color("#17238a")
  # hex_color ="#17238a"
  # # "#4caf50"  # 色を指定
  # text = "colored text" # 表示するテキスト

  # # 16進数カラーコードをrgbに変換する関数


  #   hex = substr(hex_color, 2) # '#'を削除
  #   r = strtonum("0x" substr(hex, 1, 2))
  #   g = strtonum("0x" substr(hex, 3, 2))
  #   b = strtonum("0x" substr(hex, 5, 2))
  # # 16進数カラーコードをrgbに変換
  # # hex_to_rgb(hex_color, r, g, b)

  # # ansiエスケープコードを生成して表示
  # printf "\033[38;2;%d;%d;%dm%s\033[0m\n", r, g, b, text

}'

exit 0





echo "シェルでの var1 の値: $VAR1"
echo "シェルでの var2 の値: $VAR2"
awk 'BEGIN {
    myvar="hoge"
    system("shopt -s lastpipe; export myvar=" myvar); # export
    print "awk 内での myvar の値: " myvar
}'

echo "シェルでの myvar の値: $myvar" # シェルで出力
exit 0
shopt -s lastpipe
echo 'line1\nline2' | read -d '' anArg
echo "$anArg"
exit 0
read aa <
echo "my_value" | read myvar

echo "myvar の値: $myvar"
read var4 <<EOF
another value
EOF
echo "var4 の値: $var4"
exit 0
awk 'BEGIN {
  var1 = "value1"
  var2 = "value2"
  print "VAR1=" var1, "VAR2=" var2 # スペース区切りで出力
}' | while read -r line; do
  eval "$line" # eval で変数を展開
done
echo ${line}
exit 0

export AA="aa"
awk 'BEGIN {
    myvar="myvalue_from_awk"
    # シェルコマンドを実行して環境変数を設定
    system("export MYVAR=myvar; echo in ${MYVAR}" )
    print "awk 内で MYVAR を設定しました: " ENVIRON["MYVAR"]"--"ENVIRON["AA"]
}'
echo "MYVAR ${MYVAR}"
echo "AA ${AA}"
exit 0
set -m
echo 'line1\nline2' | read -d '' anArg
echo "$anArg"
exit 0
awk 'BEGIN {
	cmd= "date 1>&2"
  if((cmd | getline now) > 0){
	  print "現在の時刻は: " now
  }else {
  	printf( "%s err: ", NR) > "/dev/stderr"  
  }
  close(cmd) # パイプを閉じる
}'

exit 0
# INI_VALUE ON	CW	OFF	NO	"-"	"-"	"-"	"-"	"-"	896.sh	"-"	"-"
yad --text="second tab with text" \
	--form --field=aaaaa:RO "aaaa" \
	--button  gtk-edit:2 \
    --button  gtk-cancel:1\
    --button  gtk-ok:0 \

 exit 0
iin=$(yad --plug=12345 \
	--tabnum=1 \
	--text="second tab" \
	--form\
	--item-separator='!'\
	--separator='|'\
	--field='Button(BTN)!gtk-yes!popup':BTN           "bash '/home/xbabu/Desktop/share/shell/cmdclick/full_use/993.sh'" \
	--field='Button2(FBTN)!gtk-yes!popup':FBTN        '@echo "16:#00FF77"'\
	--field="Select Directory(DIR)":DIR              "/tmp/" \
	--field="Select Multiple Directories(MDIR)":MDIR '/tmp/tmp1/!/tmp/tmp2/' \
	--field="Create Directory(CDIR)":CDIR    \
	--button  gtk-edit:2 \
    --button  gtk-cancel:1\
    --button  gtk-ok:0 \
	 & \
	yad --plug=12345 \
	--tabnum=2 \
	--text="second tab with text" \
	--form --field="delete_contents \n":LBL \
	--button  gtk-edit:2 \
    --button  gtk-cancel:1\
    --button  gtk-ok:0 \
	& \
yad --notebook \
	--key=12345 \
	--tab="Tab 1" \
	--tab="Tab 2" \
	--button  gtk-edit:2 \
    --button  gtk-cancel:1\
    --button  gtk-ok:0 )
signal=$?
echo "${iin}"
echo ${signal}

# ipcrm -M 12345 2>/dev/null
exit 0
yad --form\
      --item-separator='!'\
      --separator='|'\
      --field='Button(BTN)!gtk-yes!popup':BTN           "bash '/home/xbabu/Desktop/share/shell/cmdclick/full_use/993.sh'" \
      --field='Button2(FBTN)!gtk-yes!popup':FBTN        '@echo "16:#00FF77"'\
      --field="Select Directory(DIR)":DIR              "/tmp/" \
      --field="Select Multiple Directories(MDIR)":MDIR '/tmp/tmp1/!/tmp/tmp2/' \
      --field="Create Directory(CDIR)":CDIR            "/tmp/"
exit 0
yad --form\
      --item-separator='!'\
      --separator='|'\
      --field="Hidden (H)":H                           "hidden" \
      --field="Read Only(RO)":RO                       "read only" \
      --field='Number(NUM)':NUM                        '3.14!3.00..4.00!0.01!2' \
      --field="Checkbox(CHK)":CHK                      "true" \
      --field="Combo Box(CB)":CB                       'combo:fox!bear!panda' \
      --field="Editable Combo Box(CBE)":CBE            'fox!bear!panda' \
      --field="SelectFile(FL)":FL                      "/tmp/01.txt" \
      --field="Select Multiple Files(MFL)":MFL         '/tmp/02.txt!/tmp/03.txt' \
      --field="Create File(SFL)":SFL                   "/tmp/new.txt" \
      --field="Select Directory(DIR)":DIR              "/tmp/" \
      --field="Select Multiple Directories(MDIR)":MDIR '/tmp/tmp1/!/tmp/tmp2/' \
      --field="Create Directory(CDIR)":CDIR            "/tmp/new_tmp/"\
      --field="Select Font(FN)":FN                     "Sans Bold 10" \
      --field="Date(DT)":DT                             '2020:01:31' \
         --date-format="%Y:%m:%d"\
      --field="Scale(SCL)":SCL                          "50" \
      --field="Select Color(CLR)":CLR                   '#FF7700' \
      --field='Button(BTN)!gtk-yes!popup':BTN           "echo %1" \
      --field='Button2(FBTN)!gtk-yes!popup':FBTN        '@echo "16:#00FF77"' \
      --field="Text Label(LBL)":LBL                     "" \
      --field="Text(TXT)":TXT                           "text" \
      --field="Simple Text(no type)"                    "simple text"
exit 0

word=aa

echo_word(){
	echo "${word}"
}
echo_word &
exit 0
max_pass_length=40
pass_length=30
i=0
password=
prompt=$'     \u2502 Passphrase: '

clear
echo -e "\e[32;40m\e[H"

echo -e "     \u250C\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2510     "
echo -e "     \u2502 Please enter the passphrase to                       \u2502     "
echo -e "     \u2502 protect your new key                                 \u2502     "
echo -e "     \u2502                                                      \u2502     "
echo -e -n "     \u2502 Passphrase: "; while [ $i -lt $pass_length ]; do echo -e -n "_"; i=$(expr $i + 1); done; while [ $i -lt $max_pass_length ]; do echo -e -n " "; i=$(expr $i + 1); done; echo -e " \u2502     "
echo -e "     \u2502                                                      \u2502     "
echo -e "     \u2502       <OK>                              <Cancel>     \u2502     "
echo -e "     \u2514\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2518     "


echo -e "\e[5;H"

# Read password

i=0
while IFS= read -p "$prompt" -r -s -n 1 char
do
    if [[ $i -eq $(expr $pass_length - 1) ]]
    then
        password+=$'\0'
        break
    fi
    if [[ $char == $'\0' ]]
    then
        break
    fi
    if [[ $char == $'\177' || $char == $'\b' ]]
    then
        if [ $i -gt 0 ]
        then
            i=$(expr $i - 1)
            prompt=$'\b_\b'
            password="${password%?}"
        else
            prompt=''
        fi
    else
        i=$(expr $i + 1)
        prompt='*'
        password+="$char"
    fi
done

# Select <OK> or <Cancel>

choice=1

echo -e -n "\e[8;14H\e[30;42m<OK>\e[0m\e[10H"
while read -r -s -n 1 ui; do
    case "$ui" in
    $'\x1b')    # Handle ESC sequence.
        # Flush read. We account for sequences for Fx keys as
        # well. 6 should suffice far more then enough.
        read -r -s -n 1 -t 0.1 char
        if [[ "$char" == "[" ]]; then
            read -r -s -n 1 -t 0.1 char
            case "$char" in
            #"A") printf "Up\n";;
            #"B") printf "Down\n";;
            "C") # right
                echo -e -n "\e[8;14H\e[32;40m<OK>\e[0m" 
                echo -e -n "\e[8;48H\e[30;42m<Cancel>\e[0m"
                echo -e -n "\e[10H"
                choice=0;;
            "D") # left
                echo -e -n "\e[8;14H\e[30;42m<OK>\e[0m" 
                echo -e -n "\e[8;48H\e[32;40m<Cancel>\e[0m"
                echo -e -n "\e[10H"
                choice=1;;
            esac
        fi
        # Flush "stdin" with 0.1  sec timeout.
        read -rsn5 -t 0.1
        ;;
    $'\0')
        break ;;     
    # Other one byte (char) cases. Here only quit.
    q)
        choice=1
        break;;
    esac
done

# Show result

if [[ choice -eq 1 ]]
then
    echo "Password: $password"
else
    echo "Operation canceled"
fi

exit 0
      E='echo -e';e='echo -en';trap "R;exit" 2
    ESC=$( $e "\e")
   TPUT(){ $e "\e[${1};${2}H";}
  CLEAR(){ $e "\ec";}
  CIVIS(){ $e "\e[?25l";}
   DRAW(){ $e "\e%@\e(0";}
  WRITE(){ $e "\e(B";}
   MARK(){ $e "\e[7m";}
 UNMARK(){ $e "\e[27m";}
      R(){ CLEAR ;stty sane;$e "\ec\e[37;44m\e[J";};
   HEAD(){ DRAW
           for each in $(seq 1 13);do
           $E "   x                                          x"
           done
           WRITE;MARK;TPUT 1 5
           $E "BASH SELECTION MENU                       ";UNMARK;}
           i=0; CLEAR; CIVIS;NULL=/dev/null
   FOOT(){ MARK;TPUT 13 5
           printf "ENTER - SELECT,NEXT                       ";UNMARK;}
  ARROW(){ read -s -n3 key 2>/dev/null >&2
           if [[ $key = $ESC[A ]];then echo up;fi
           if [[ $key = $ESC[B ]];then echo dn;fi;}
     M0(){ TPUT  4 20; $e "Login info";}
     M1(){ TPUT  5 20; $e "Network";}
     M2(){ TPUT  6 20; $e "Disk";}
     M3(){ TPUT  7 20; $e "Routing";}
     M4(){ TPUT  8 20; $e "Time";}
     M5(){ TPUT  9 20; $e "ABOUT  ";}
     M6(){ TPUT 10 20; $e "EXIT   ";}
      LM=6
   MENU(){ for each in $(seq 0 $LM);do M${each};done;}
    POS(){ if [[ $cur == up ]];then ((i--));fi
           if [[ $cur == dn ]];then ((i++));fi
           if [[ $i -lt 0   ]];then i=$LM;fi
           if [[ $i -gt $LM ]];then i=0;fi;}
REFRESH(){ after=$((i+1)); before=$((i-1))
           if [[ $before -lt 0  ]];then before=$LM;fi
           if [[ $after -gt $LM ]];then after=0;fi
           if [[ $j -lt $i      ]];then UNMARK;M$before;else UNMARK;M$after;fi
           if [[ $after -eq 0 ]] || [ $before -eq $LM ];then
           UNMARK; M$before; M$after;fi;j=$i;UNMARK;M$before;M$after;}
   INIT(){ R;HEAD;FOOT;MENU;}
     SC(){ REFRESH;MARK;$S;$b;cur=`ARROW`;}
     ES(){ MARK;$e "ENTER = main menu ";$b;read;INIT;};INIT
  while [[ "$O" != " " ]]; do case $i in
        0) S=M0;SC;if [[ $cur == "" ]];then R;$e "\n$(w        )\n";ES;fi;;
        1) S=M1;SC;if [[ $cur == "" ]];then R;$e "\n$(ifconfig )\n";ES;fi;;
        2) S=M2;SC;if [[ $cur == "" ]];then R;$e "\n$(df -h    )\n";ES;fi;;
        3) S=M3;SC;if [[ $cur == "" ]];then R;$e "\n$(route -n )\n";ES;fi;;
        4) S=M4;SC;if [[ $cur == "" ]];then R;$e "\n$(date     )\n";ES;fi;;
        5) S=M5;SC;if [[ $cur == "" ]];then R;$e "\n$($e by oTo)\n";ES;fi;;
        6) S=M6;SC;if [[ $cur == "" ]];then R;exit 0;fi;;
 esac;POS;done
exit 0

I=$(gum style --padding "1 5" --border double --border-foreground 212 "I")
LOVE=$(gum style --padding "1 4" --border double --border-foreground 57 "LOVE")
BUBBLE=$(gum style --padding "1 8" --border double --border-foreground 255 "Bubble")
GUM=$(gum style --padding "1 5" --border double --border-foreground 240 "Gum")

I_LOVE=$(gum join "$I" "$LOVE")
BUBBLE_GUM=$(gum join "$BUBBLE" "$GUM")
gum join --align center --vertical "$I_LOVE" "$BUBBLE_GUM"


exit 0
yad --file\
    --filename="${HOME}"\
    --file-filter='sh ファイル | *.sh' \
    --multiple \
    --separator="\t" \
    --add-preview 


exit 0
val="ああいうえ
あかちあ
ｊｋじょぴたえ"
yad_value=$(yad --form\
      --item-separator='!'\
      --separator='|'\
      --field="Text(TXT)":TXT  "${val}" )
echo -e "${yad_value}"
exit 0
cat <<EOF | bash
subl
EOF

exit 0
start_section_str="### setting start"
end_section_str="### setting end"
start_cmd_section_str="### cmd_section"
end_cmd_section_str="### cmd_ssecttin"

INI_CONTESNTS="
aaa=bb
${start_section_str}
terminalDo=OFF
openWhere=CW
terminal_size=RMAX
terminalFocus=OFF
editExecute=N
setVariableTypes=\"VAL1=AA,val2=cc,val=3\"
beforeCommand=
afterCommand=cc
scriptFileName=
${end_section_str}

${start_cmd_section_str}
val1=bbb
val2='aa bb'
val3=\"cc aa\"
${end_cmd_section_str}
"

ALL_KEY_CON="terminalDo
openWhere
terminal_size
terminalFocus
editExecute
setVariableTypes
beforeCommand
afterCommand
scriptFileName
val1
val2
val3"

ini_value="ON
CW
RMAX
OFF
E
\"VAL1=AA,val2=cc,val=3\"
\"-\"
-
'-'
CCCCCCCCCC
'aa bbbbb'
\"333 aa\""

time echo "${INI_CONTESNTS}" \
	| awk \
	-v ini_value="${ini_value}" \
	-v ALL_KEY_CON="${ALL_KEY_CON}" \
	'
	{	
		ini_one_key=substr(ALL_KEY_CON, 0, index(ALL_KEY_CON, "\n"))
		replace_ini_one_key=ini_one_key
		# print "ini_one_key "ini_one_key
		gsub("\n", "", ini_one_key)
		ini_one_value=substr(ini_value, 0, index(ini_value, "\n"))
		replace_ini_one_value=ini_one_value
		gsub("\n", "", ini_one_value)
		if($0 !~ "^"ini_one_key"="){
			print $0
			next
		}
		gsub("^\x27-\x27$", "", ini_one_value)
		gsub("^\x22-\x22$", "", ini_one_value)
		gsub("^-$", "", ini_one_value)
		print ini_one_key"="ini_one_value
		gsub(replace_ini_one_key, "", ALL_KEY_CON)
		gsub(replace_ini_one_value, "", ini_value)
	}
	'

exit 0
ini_file_dir_path="/home/haumi/cmdclick/default"
time ls -ultF "${ini_file_dir_path}" \
	| awk -v display_ini_file_dir_path="display_ini_file_dir_path" \
		-v ini_file_dir_path="${ini_file_dir_path}" \
		'
		{
			nine_field_later_str=substr($0, index($0, $9), length($0))
			gsub(/\x2A$/, "", nine_field_later_str)
			if(!match(nine_field_later_str, /\.sh$/)) next
			print nine_field_later_str"\t"ini_file_dir_path
		}'

time ls -ultF "${ini_file_dir_path}" \
	| awk -v display_ini_file_dir_path="display_ini_file_dir_path" \
		-v ini_file_dir_path="${ini_file_dir_path}" \
		'
		BEGIN {
			print "[display_ini_file_dir_path]"
			display_count = 0
		}
		{
			nine_field_later_str=substr($0, index($0, $9), length($0))
			gsub(/\x2A$/, "", nine_field_later_str)
			if(!match(nine_field_later_str, /\.sh$/)) next
			print nine_field_later_str"\t"ini_file_dir_path
			display_count++
		}
		END {
			if(!display_count) print "-"
		}'

# if(!count_pre_match){
# 			match_str = "^"$0"="
# 		}else{
# 			match_str = "\n"$0"="
# 		}
# 		print "match_str "match_str 
# 		if(INI_CONTESNTS !~ match_str) next
# 		print "match "$0" ==================================="
# 		ini_one_value=substr(ini_value, 0, index(ini_value, "\n"))
# 		print "ini_one_value "ini_one_value
# 		if(!count_pre_match){
# 			gsub(match_str, $0"="ini_one_value, INI_CONTESNTS)
# 		}else {
# 			gsub(match_str, "\n"$0"="ini_one_value, INI_CONTESNTS)
# 		}
# 		gsub(ini_one_value, "", ini_value)
# 		print "ini_value "ini_value
# 		next
exit 0

time xwininfo -name panel \
		| rga -e "Width" -e "Height" \
		|  sed "s|[^0-9]||g"\

time xwininfo -name panel \
	| awk '{
		print $0
		if($0 ~ "Width") {
			gsub(/[^0-9]/, "", $0)
			print $0
		}
		if($0 ~ "Height"){ 
			gsub(/[^0-9]/, "", $0)
			print $0
		}
	}'
exit 0
CC_TERMINAL_NAME="CCerminal"

WINDOW_TITLE="Command Click"
time wmctrl -lx 
echo --
time wmctrl -lx | rga -v "${WINDOW_TITLE}" | awk '{print $1"\t"$3}' | rga terminal | tail -n -1 | awk '{print $1}'

time wmctrl -lx \
| awk \
-v TARGET_TERMINAL_NAME="terminal" \
-v WINDOW_TITLE="${WINDOW_TITLE}" \
'{
	if($0 ~ WINDOW_TITLE) next
	if($0 !~ TARGET_TERMINAL_NAME) next
	last_window_id=$1
}
END {
	print last_window_id
}' 

exit 0
time wmctrl -lx | rga "${CC_TERMINAL_NAME}" | tail -n -1 | awk '{print $1}'

time wmctrl -lx \
| awk \
-v TARGET_TERMINAL_NAME="${CC_TERMINAL_NAME}" \
'{
	if($0 !~ TARGET_TERMINAL_NAME) next
	print $1
	exit
}' 




exit 0


start_section_str="### setting start"
end_section_str="### setting end"

test_val="
aaa=bb
${start_section_str}
terminalDo=OFF
openWhere=CW
terminal_size=RMAX
terminalFocus=OFF
editExecute=N
setVariableTypes=aaa
beforeCommand=
afterCommand=cc
scriptFileName=
${end_section_str}
bbb=bbb"

default_val="
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName="


time echo "${test_val}" \
	| awk \
	-v default_setting_con="${default_val}" \
	-v start_section_str="^${start_section_str}$" \
	-v end_section_str="^${end_section_str}$" \
	\
	'
	BEGIN {
		count_start_section_str = 0
		count_end_section_str = 0
		ini_setting_default_value_cons_of["terminalDo"]="ON"
		ini_setting_default_value_cons_of["openWhere"]="CW"
		ini_setting_default_value_cons_of["terminal_size"]="MAX"
		ini_setting_default_value_cons_of["terminalFocus"]="ON"
		ini_setting_default_value_cons_of["editExecute"]="N"
		ini_setting_default_value_cons_of["setVariableTypes"]=""
		ini_setting_default_value_cons_of["beforeCommand"]=""
		ini_setting_default_value_cons_of["afterCommand"]=""
		ini_setting_default_value_cons_of["setVariableTypes"]=""

	}
	{	match_start_section_str = match($0, start_section_str)
		if(match_start_section_str) {
			count_start_section_str++
			next
		}
		if(\
			count_start_section_str == 0 \
			|| count_start_section_str >=2 \
		) next
		if($0 ~ end_section_str) {
			count_end_section_str++ 
			next
		}
		if(count_end_section_str) next
		set_value=substr(\
			$0, \
			index($0, "=")+1, \
			length($0) \
		)
		cur_key=substr(\
			$0, \
			0, \
			index($0, "=")-1 \
		)
		print "## cur_key "cur_key
		print "## set_value "set_value
		cur_default_value = ini_setting_default_value_cons_of[cur_key]
		cur_key_row_all = cur_key"=[^=]*\n" 
		cur_key_row_all_end = cur_key"=$" 
		cur_key_equal=cur_key"="
		if (set_value != ""){
			sub(cur_key_row_all, cur_key_equal""set_value"\n", default_setting_con) 
			sub(cur_key_row_all_end, cur_key_equal""set_value, default_setting_con) 
			next
		}
		print "ini_setting_default_value_cons_of "ini_setting_default_value_cons_of["aaa"]
		print "set_value nasi "
		print "cur_default_value "cur_default_value
		if (\
			cur_default_value != "" \
		) {
			print "cur_default_value set" 
			sub(cur_key_row_all, cur_key_equal""cur_default_value"\n", default_setting_con) 
			sub(cur_key_row_all_end, cur_key_equal""cur_default_value"\n", default_setting_con) 
		}
		sub(cur_key_row_all, cur_key_equal"-\n", default_setting_con)
		sub(cur_key_row_all_end, cur_key_equal"-", default_setting_con) 
	}
	END {
		print "default_setting_con"
		print default_setting_con
		print "---"
		print gsub(/[a-zA-Z0-9_-]*=/, "", default_setting_con)
		print "default_setting_con"
		print default_setting_con
		print "---"
	}
	'


exit 0
wmctrl -i -a "27270046"
exit 0
echo -e "val1=aa\nval2=\nval3=cc" \
| awk '
{
	if($0 ~ "^[a-zA-Z0-9_-]*=$"){
		print "-"
		next
	}
	print substr($0, index($0, "=")+1, length($0))
}'


COMMAND_CLICK_EXTENSION='\.sh'
display_ini_file_dir_path="display_ini_file_dir_path"


value="111 222 333 444 555 666 77 88 999 xxx qqqq sss .sh"

echo "${value}" | awk  '
BEGIN {
	# print "["display_ini_file_dir_path"]"
}
{
	# print index($0, "$")
	# gsub(/\x2A$/, "", $9)
	print substr($0, index($0, $9), length($0))
	# if(!match($9, /\.sh$/)) next
	# for(i=9;i<NF;++i){printf("%s=",$i)}print $NF"\t""aaa"
}'


exit 0

time ls -ultF  "/home/haumi/デスクトップ/share/shell/cmdclick/full_use" | sed 's/\*$//g' | rga ''${COMMAND_CLICK_EXTENSION}'' | awk '{print $9}' | sed -e '1i ['${display_ini_file_dir_path}']' -e 's/$/\t'${sed_dir_path}'/'



time ls -ultF  "/home/haumi/デスクトップ/share/shell/cmdclick/full_use" \
| awk -v display_ini_file_dir_path="${display_ini_file_dir_path}" '
BEGIN {
	print "["display_ini_file_dir_path"]"
}
{
	gsub(/\x2A$/, "", $9)
	if(!match($9, /\.sh$/)) next
	for(i=9;i<NF;++i){printf("%s=",$i)}print $NF"\t""aaa"
}'
exit 0
start_section_str="cmdclick start"
end_section_str="cmdclick end"
value="val1=aa
val2=
val3=bb bb
val4=\"cc cc\"
val5=\"dd dd\" 
val7='ee ee'
val7=gg gg 
"

value="bb bb\t\"cc cc\"\t\"dd1 dd1\t\"dd dd \tee ee'\t'gg gg'\t'gg2 gg2"
time echo -e "${value}" \
      | tr '\t' '\n' \
      | sed 's/^"-"$//' \
      | sed 's/^"-"/-/' \
      | sed 's/\\"\\\-\\"/-/' \
      | sed -r 's/^"(.*)( .)(.*)"$/\1\2\3/' \
      | sed  -re "s/(.*)( .)(.*)/\"\1\2\3\"/"\

time echo -e "${value}" \
	| tr '\t' '\n' \
	| awk '
	{
		space_exist = match($0, /\x20/)
		if(!space_exist) next
		signle_quote_surround = match($0, /^\x27.*\x27$/)
		print "signle_quote_surround "signle_quote_surround
		if(signle_quote_surround) next
		prefix_signle_quote_surround = match($0, /^\x27/)
		if(prefix_signle_quote_surround){
			print $0"\x27";
			next
		}
		suffix_signle_quote_surround = match($0, /\x27$/)
		if(suffix_signle_quote_surround){
			print "\x27"$0;
			next
		}
		double_quote_surround = match($0, /^\x22.*\x22$/)
		print "double_quote_surround "double_quote_surround
		if(double_quote_surround) next
		prefix_double_quote_surround = match($0, /^\x22/)
		if(prefix_double_quote_surround){
			print $0"\x22";
			next
		}
		suffix_double_quote_surround = match($0, /\x22$/)
		if(suffix_double_quote_surround){
			print "\x22"$0;
			next
		}
		print "\x22"$0"\x22"
		# print substr($0, 1, index($0, "="))
	}' 



exit 0


time echo "${value}" \
			| rga "\s" \
			| rga -e "^[a-zA-Z0-9_-]*=[^\"']" -e "[^\"']$" \
			| rga -o "^[a-zA-Z0-9_-]*="


time echo "${value}" \
	| awk '{
		# print $0
		space_exist = match($0, /\x20/)
		# print "space_exist "space_exist
		if(!space_exist) next
		signle_quote_surround = match($0, /^[a-zA-Z0-9_-]*=\x27.*\x27$/)
		# print "signle_quote_surround "signle_quote_surround
		if(signle_quote_surround) next
		double_quote_surround = match($0, /^[a-zA-Z0-9_-]*=\x22.*\x22$/)
		# print "double_quote_surround "double_quote_surround
		if(double_quote_surround) next
		print substr($0, 1, index($0, "="))
	}' 
exit 0



time echo "${value}" \
		| rga -e "${start_section_str}$" \
			-e "${end_section_str}$" \
		| uniq | wc -l

time echo "${value}" \
	| awk \
		-v start_section_str="### ${start_section_str}$" \
		-v end_section_str="### ${end_section_str}$"\
	'
	BEGIN {
		count_start_section_str = 0
		count_end_section_str = 0
	}
	{
		if(match($0, start_section_str)) count_start_section_str=1
		if(match($0, end_section_str)) count_end_section_str=1
	}
	END {
		print count_start_section_str + count_end_section_str
	}
	'
exit 0

time echo "${value}" \
		| rga -e "${start_section_str}" \
			-e "${end_section_str}" \
		| wc -l

time echo "${value}" \
	| awk \
		-v start_section_str="${start_section_str}" \
		-v end_section_str="${end_section_str}"\
	'
	BEGIN {
		count_start_section_str = 0
		count_end_section_str = 0
	}
	{
		if(match($0, start_section_str)) count_start_section_str++
		if(match($0, end_section_str)) count_end_section_str++
	}
	END {
		print count_start_section_str + count_end_section_str
	}
	'

exit 0
		# print "match($0, '${end_section_str}') "match($0, '${end_section_str}')
		# if(match($0, '${start_section_str}')) count_start_section_str++
		# if(match($0, '${end_section_str}')) count_end_section_str++
		# print "count_start_section_str "count_start_section_str
		# print "count_end_section_str "count_end_section_str
value="val1=aa
val2=
val3=bb"
time echo "${value}" | grep "val1=" | sed 's/val1\=//g'

time echo "${value}" | sed -e '/val1=/!d'  -e 's/val1\=//g'

val1="val1"
time echo "${value}" | awk '
{
	val1="^'${val1}'="
	if(gsub(val1, "", $0)) print $0
}'


exit 0
time echo "& < >" | sed 's/\&/\&amp;/g' \
    | sed 's/</\&lt;/g' \
    | sed 's/>/\&gt;/g' \
    | sed 's/"/\&quot;/g' \
    | sed "s/'/\&apos;/g" 

time echo "& < >" | sed -e 's/\&/\&amp;/g' \
    -e's/</\&lt;/g' \
    -e 's/>/\&gt;/g' \
    -e 's/"/\&quot;/g' \
    -e "s/'/\&apos;/g" 
exit 0
sqeeze_con='terminalDo=ON!OFF
openWhere=CW!NT!NW
terminal_size=MAX!RMAX!LMAX!DF
terminalFocus=OFF!ON
editExecute=N!C!E
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName='


test_val="
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=N
setVariableTypes=aaa
beforeCommand=
terminalDo=OFF
afterCommand=cc
scriptFileName=cd_os_goods.sh"

con2="dd"

sqeeze_con_of='sqeeze_con_of["terminalDo"]="ON!OFF"
	sqeeze_con_of["openWhere"]="CW!NT!NW"
	sqeeze_con_of["terminal_size"]="MAX!RMAX!LMAX!DF"
	sqeeze_con_of["terminalFocus"]="OFF!ON"
	sqeeze_con_of["editExecute"]="N!C!E"'
terminalDo="terminalDo"
echo "${test_val}" | awk -F '=' -v sqeeze_con="${sqeeze_con}" '
BEGIN {
	sqeeze_con_of["${terminalDo}"]="ON!OFF"
	sqeeze_con_of["openWhere"]="CW!NT!NW"
	sqeeze_con_of["terminal_size"]="MAX!RMAX!LMAX!DF"
	sqeeze_con_of["terminalFocus"]="OFF!ON"
	sqeeze_con_of["editExecute"]="N!C!E"
}
{
	match_num = match(sqeeze_con, $1)
	if(match_num <= 0) next
	# print index( sqeeze_con, $1 )
	# print index( sqeeze_con, "\n" )
	current_parameter_value=sqeeze_con_of[$1]
	if($1=="") next
	if(current_parameter_value<=0){
		printf $1"="
		for(i=2;i<NF;++i){printf("%s=",$i)}print $NF
		next
	}
	current_value=$2
	current_value_hat="^"current_value"!"
	# print "current_value_hat "current_value_hat
	current_extra="!"current_value
	# print "current_value "current_value
	# print "current_extra "current_extra
	success_bool = gsub(current_value_hat, "^"current_value"!", current_parameter_value)
	# print "success_bool "success_bool
	if(success_bool<=0) gsub(current_extra, "!^"current_value, current_parameter_value)
	print $1":CB="current_parameter_value
	# print $0

}'
exit 0
echo "${test_val}" | awk -v con="${sqeeze_con}" '{
	r = gensub( /(aaa)/, "", "g", con )
	print r 
}'
exit 0
echo "${test_val}" | awk -F '=' -v sqeeze_con="${sqeeze_con}" '
{
	r = gensub( /(aaa)/, "", "g", sqeeze_con )
	# current_parameter_str=gensub(/aa/, "&", "g", sqeeze_con)
	print r
}

'


exit 0
con="aaa
bbb
ccc"

con2="dd"
con_list="aa,bb"
echo "${con2}" | awk -v con="${con}" '
BEGIN {
	names[1] = "Apple";
    names[2] = "Orange";
    names[3] = "Banana";
}
{
	print names[1]
}'
exit 0

echo "${con2}" | awk -v con="${con}" '{
	r = index(con, "bbb")
	print r 
}'

exit 0
echo "${con2}" | awk -v con="${con}" '{
	r = gensub( /(aaa)/, "", "g", con )
	print r 
}'

exit 0
echo "${con2}" | awk -v con="${con}" '{
	gsub( /^.*aaa=/, "&", con )
	print $1 con
}'

exit 0
time echo -e "word1\t222\nword2\t333" \
  		| cut -f1 \
  		| sed 's/^/\-\-field\=/'

time echo -e "word1\t222\nword2\t333" \
      | awk -F '\t' '{
        print "--field="$1
      }' \


exit 0
time echo "word1:CB=qord=w4er" \
  	| cut -d= -f1 \
  	| sed 's/\:CB$//'\

time echo "word1:CB=qord=w4er" \
    | awk -F '=' '{gsub( /:CB$/, "", $1);print $1}'

exit 0
time echo -e "aa\nbb\nee\ncc\ndd" \
	| sed -n '/aa/,/cc/p' \
	| sed '/aa/d' \
	| sed '/cc/d' \
	| rga "^[a-zA-Z0-9_-]{1,100}="

time echo -e "aa\nbb\nee\ncc\ndd" \
	| awk '/aa/{flag=1}/cc/{flag=0} flag' \
	| rga "^[a-zA-Z0-9_-]{1,100}="

time echo -e "aa\nbb=\nee\ncc\ndd" \
	| awk 'BEGIN {
		    sum_aa = 0
		    sum_cc = 0
		}
		{
		    if (($0 == "aa") )
		        sum_aa += 1
		    if (($0 == "cc"))
		        sum_cc += 1
		    if(\
		    	sum_cc==0 \
		    	&& sum_aa>=1 \
		    	&& $0 != "aa" \
		    	&& $0 != "cc"\
		    	&& $0 ~ "^[a-zA-Z0-9_-]{1,100}=" \
		    )
		        print $0
		}
	'
# awk -F, '{if(substr($2,1,3)=="301" && ($15=="996" || $15=="429") && $5>=030000 && $5<=035000) print $2"|"$15"|"$5}' 2017020* | head -10

exit 0
set -u
# default_value=2
echo ${default_value:-default}
exit 0 
function return_check(){
	return 10
}
return_check
echo $?
exit 0
echo aaa
exit 0

return_status=aa
expr "${return_status}" + 1 : "[0-9]*$" >&/dev/null
expr_num=$(expr "${return_status}" + 1 : "[0-9]*$" >&/dev/null)
if ! expr "${return_status}" + 1 : "[0-9]*$" >&/dev/null ;then
	echo ari
fi
echo ${expr_num}
exit 0
cat_func0(){
	cat <<- EOF
		x-terminal-emulator &
		echo end1
	EOF
}
export -f cat_func0

cat_func1(){
	cat <<- EOF
		x-terminal-emulator &
		echo end2
	EOF
}

cat_list=("cat_func0" "cat_func1")
fanc0=0
func1=1
func_num="func0"
bash -c "cat_func0"
bash -c "${cat_list[${!func_num}]}"
exit 0


cat_func(){
	cat <<- EOF | bash
		x-terminal-emulator &
		echo end
	EOF
}
end_val=$(cat_func)
echo ${end_val}
exit 0

# function bprint(){
# 	echo "aa"
# }
. "/home/xbabu/Desktop/share/shell/cmdclick/full_use/import_test.sh"
bprint
exit 0
value="a"
case "${value}" in 
	*) return;; esac
echo ok

exit 0
echo "[ label test ] [ label test 2  [ label test 3] aaaa

" | rga -o "\[.*\]" | sed -e 's/\[/\n[/g' -e 's/\]/]\n/g' | sed '/^$/d' | sed '/[^]]$/d' | sed -e 's/\[//' -e 's/\]//' | sed '/[][]/d'


exit 0
#lxterminal --title="CmdClickTitle" --geometry=200x200 -e "sleep 5; exit 0" 1>/dev/null 2>&1 &
IMPORT_CMDCLICK_VAL=1
. /home/xbabu/Desktop/share/shell/create_open_linux/dirs/usrlocalbin/cmdclick_dir/exec_cmdclick.sh
. /home/xbabu/Desktop/share/shell/create_open_linux/dirs/usrlocalbin/cmdclick_dir/lib/input_gui.sh
exit 0
lxterminal --title="CmdClickTitle" -e "/home/xbabu/cmdclick/default/489.sh"
#xfce4-terminal --title="mytitle" --geometry=200x200 -x sleep 10	 &
PID=$!
while true
	do
		sleep 0.1
		lxwmId=$(wmctrl -lx | grep "lxterminal.Lxterminal" | awk '{print $1}') 
		case "${lxwmId}" in "");; *) break;; esac 
	done
echo ${lxwmId}
wmctrl  -r CmdClickTitle -e 0,100,100,1280,800
wait $PID
echo 000
