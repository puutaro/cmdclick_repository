#!/bin/bash


### LABELING_SECTION_START
# * terminalDo is terminal screen select option
#  - ON: cmdclick terminal (default)
#  - TERMUX: termux terminal,
#  - OFF: no terminal(backend exec)
# * terminalSizeType is cmdclick terminal size option
#  - OFF: no adjust (default)
#  - LONG: LongSize
#  - SHORT: ShortSize
# * terminalOutputMode decide output mode in cmdclick terminal
#  - NORMAL: normal terminal output (default)
#  - REFLASH: Before terminal output, screen resflesh
#  - REFLASH_AND_FIRST_ROW: Before terminal output, screen resflesh and focus first row
#  - DEBUG: stdr + stderr
#  - NO: no output (bacground exec)
# * onAutoExec is ready for start and end script
#  - ON: start or end exec on
#  - OFF: exec off (default)
# * onUpdateLastModify is how updating file last modified status when executing
#  - ON: update this (default)
#  - OFF: no update this
# * historySwitch: switch app history with url history
#  - ON: switch
#  - OFF: no switch
#  - INHERIT: inherit config setting (default)
# * onHistoryUrlTitle is how adding url title to history
#  - ON: add
#  - OFF: no
# * urlHistoryOrButtonExec switch url history or button script exec
#  - INHERIT: inherit config setting
#  - URL_HISTORY: switch url history
#  - BUTTON_EXEC: switch url button script exec
# * onUrlLaunchMacro: url launch macro(when set, cmdclick web terminal don't output)
#  - OFF: no launch
#  - RECENT: recent use url launch
#  - FREQUENCY: most use url launch
# * terminalFontZoom adjust terminal font size (percentage)
# * terminalFontColor adjust terminal font color
# * terminalColor adjust terminal background color
# * setVariableTypes is cmdsection gui edit mini program, reference to github for detail (like gtk yad)
#  - ex) spinner: {cmdVariable}:CB=ON!OFF  
#  - ex) num crementer: {cmdVariable}:NUM=1!1..100!1 (({init})!{min}..{max}!{step})
#  - ex) file selector: {cmdVariable}:FL=
#  - ex) button: {cmdVariable}:BTN=
#    - button execute command 
#      ex) echo $0  
#             ("$0" is current shell path
#      ex) BackStack ls
#             ("BackStack" is backstack, only work when prefix
#      ex) top -n 1 > /dev/null  
#                (when suffix is "> /dev/null" or "> /dev/null 2>&1", no output
#  - ex) dir selector: {cmdVariable}:DIR=
#  - ex) read only: {cmdVariable}:RO=
#  - ex) password: {cmdVariable}:H=
#  - enable multiple specification
#  - ex) 
#  setVariableTypes="{cmdVar1}:CB=ON!OFF"
#  setVariableTypes="{cmdVar2}:FL="
#  setVariableTypes="..."
# * beforeCommand is before shell script execute, run command
# * afterCommand is after shell script execute, run command
# * scriptFileName is your shell file name
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=TERMUX
editExecute=NO
terminalSizeType=OFF
terminalOutputMode=NORMAL
onUpdateLastModify=ON
historySwitch=INHERIT
urlHistoryOrButtonExec=INHERIT
terminalFontZoom=0
terminalColor=
terminalFontColor=
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=yewtube.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
url1=https://www.youtube.com/watch?v=Wd8PiRKpxwQ
url2=https://www.youtube.com/watch?v=iEg1FsptGfs
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


mpv --no-video --shuffle --audio-buffer=2 --demuxer-max-bytes=800000KiB --cache=yes    --loop-playlist=inf --playlist="/storage/emulated/0/Documents/cmdclick/AppDir/default/Playlist.txt"
exit 0
set player mpv
set vlc_dummy_interface true
yt playurl "${url1}"
yt playurl "${url2}"