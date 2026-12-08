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
scriptFileName=employ_crawller.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail

source "${HOME}/venv/bin/activate"
# python main.py
# cd /home/haumi/デスクトップ/share/shell/cmdclick/employ/employ_crawlerDir/freelance_crawler || exit 1
cd "/home/haumi/デスクトップ/share/shell/cmdclick/employ/employ_crawlerDir/scrape_startup"
python scraping_startup.py
