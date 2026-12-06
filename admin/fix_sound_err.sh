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
scriptFileName=fix_sound_err.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


# または（最近のUbuntuで推奨）
systemctl --user restart pulseaudio

# PipeWireを使っている場合（Ubuntu 22.04以降で多い）
systemctl --user restart pipewire pipewire-pulse wireplumber