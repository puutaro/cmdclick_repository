#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=cmdclick_distri_support_table.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
echo '
mint 20.04 xfce ok
xubuntu20.04 ok
lubuntu20.04 ok
libuntu22.04 ok 
xubuntu22.04 ok
mint22.04  mate ok
mint22.04 xfce ok
kubuntu22.04 ok
ubuntu22.04 x11 ok
debian gnome  

' \
| sed -r '1s/(.*)/\n\x1b[1;38;5;0m\1\x1b[0m/g'  \
| sed -r 's/^%%%/---\n%%%/'  \
| sed -r 's/^([ \t]{0,100}@@@ .*)/\x1b[1;38;5;20m\1\x1b[0m/' \
| sed -r 's/^([ \t]{0,100}@@ .*)/\x1b[0;38;5;20m\1\x1b[0m/' \
| sed -r 's/^([ \t]{0,100})(%%%) (.*)/\x1b[1;38;5;94m\1[\3]\x1b[0m/' \
| sed -r 's/^([ \t]{0,100})(###) (.*)/\x1b[1;38;5;22m\1\2 \3\x1b[0m/' \
| sed -r 's/^([ \t]{0,100})(##) (.*)/\x1b[0;38;5;22m\1\2 \3\x1b[0m/' \
| sed -r 's/^([ \t]{0,100})(\$\$) (.*)/\x1b[0;38;5;94m\1\3\x1b[0m/' \
| sed -r 's/^([ \t]{0,100})(\^\^\^)( .*)/\x1b[0;38;5;103m\1\3\x1b[0m/' \
| less -XR