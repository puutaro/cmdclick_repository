# YOMEL-TITLE:
List home dir con by smart

## YOMEL-LOG[1]_2026/08/07-02:47:16.990401:
### Stage: 
List bellow home directory

### Cmd: 

ls \
 "/home/xbabu"

### Stdout:

Public
fd
grsync.service
lxpanel-alternative-battery-plugin
ripgrep_all-v0.9.6-x86_64-unknown-linux-musl


## YOMEL-LOG[2]_2026/08/07-02:47:16.995282:
### Stage: 
Remove newline

### Cmd: 

tr \
 "\n" \
 " "

### Stdout:

Android Desktop Documents Downloads Music Pictures Public Templates Videos cmdclick d_pkg dev fd go grsync.service libinput-gestures lxpanel-alternative-battery-plugin mint-y-icons_1.8.3_all.deb myapp ripgrep_all-v0.9.6-x86_64-unknown-linux-musl snap startup.sh thinclient_drives 
