#!/bin/bash


### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=amJavascriptLaunch.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


retweet_js_path="$(dirname $0)/exec_retweet.js"
retweet_js_con="$(\
	cat "${retweet_js_path}" \
		| sed 's/^\/\/.*//' \
		| sed 's/^[\t ]*\/\/.*//' \
		| tr '\n' ' ' \
)"

am broadcast \
	-a "com.puutaro.commandclick.url.launch" \]
	--es url "javascript:(function() { alert(document.documentElement.outerHTML);  })();"

# am broadcast -a "com.puutaro.commandclick.url.launch" --es url "javascript:(function() { alert(document.documentElement.outerHTML); })();"
