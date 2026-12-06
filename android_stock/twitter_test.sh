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
# * setVariableTypes is cmdsection gui edit mini program, reference to github for detail (like gtk yad)
#  - ex) spinner: {cmdVariable}:CB=ON!OFF  
#  - ex) num crementer: {cmdVariable}:NUM=1!1..100!1 (({init})!{min}..{max}!{step})
#  - ex) file selector: {cmdVariable}:FL=
#  - ex) dir selector: {cmdVariable}:DIR=
#  - ex) read only: {cmdVariable}:RO=
#  - ex) password: {cmdVariable}:H=
#  - enable multiple specification
#  - ex) 
#  setVariableTypes="{cmdVar1}:CB=ON!OFF"
#  setVariableTypes="{cmdVar2}:FL="
#  setVariableTypes="..."
# * terminalFontZoom adjust terminal font size (percentage)
# * terminalFontColor adjust terminal font color
# * terminalColor adjust terminal background color
# * beforeCommand is before shell script execute, run command
# * afterCommand is after shell script execute, run command
# * scriptFileName is your shell file name
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
editExecute=ALWAYS
terminalSizeType=LONG
terminalOutputMode=REFLASH
terminalFontZoom=115
onUpdateLastModify=ON
historySwitch=INHERIT
urlHistoryOrButtonExec=INHERIT
onAdBlock=OFF
terminalFontColor=
terminalColor=
setVariableTypes="minRetweetCount:NUM=!0..10000!1"
setVariableTypes="impressionCount:NUM=!0..10000!1"
setVariableTypes="appealHour:NUM=!1..10000!1"
setVariableTypes="minLikeCount:NUM=!0..10000!1"
setVariableTypes="operator:CB=or!and"
setVariableTypes="terminalFontZoom:NUM=1..10000!1"
setVariableTypes="max_Imp_ReTweet:BTN="
beforeCommand=
afterCommand=
scriptFileName=twitter_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
searchWord=減税
minRetweetCount=
minLikeCount=
impressionCount=50
appealHour=6
max_Imp_ReTweet="bash '${0}' re > /dev/null"
operator=and
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


readonly BEARER_TOKEN="AAAAAAAAAAAAAAAAAAAAAFijlQEAAAAAHGC8DSURO9SXWq61zaY5DzEJF3Q%3Dup7ocC4heLB6L3hMw0IvZKWOoNcpMp4eYTSDIQ689JiBSzFfXL"
readonly TWEET_BASE_URL="https://twitter.com/TwitterJP/status/"

case "${minRetweetCount}" in
	"") minRetweetCount=0 ;;
esac
case "${impressionCount}" in
	"") impressionCount=0 ;;
esac
case "${minLikeCount}" in
	"") minLikeCount=0 ;;
esac


baseRequesCmd="
curl -G \
	\"https://api.twitter.com/2/tweets/search/recent\" \
	--data-urlencode \"query=${searchWord//　/ }  -is:retweet\" \
	--data-urlencode \"tweet.fields=attachments,author_id,created_at,public_metrics,source\" \
	--data-urlencode \"start_time=\$(date -u +%Y-%m-%dT%H:%M:%SZ --date ''${appealHour}' hours ago')\" \
	--data-urlencode \"max_results=100\" \
	--header 'Authorization: Bearer ${BEARER_TOKEN}'"

set -ue

jq_package_installer(){
	local jq_exist=$(\
		pkg file jq \
			| grep "not installed" \
	)
	case "${jq_exist}" in
		"") 
			return ;;
	esac
	pkg install -y jq
}

STR=""
TOTAL_TWEETS_JSON_LIST=""
create_total_tweets_json_list(){
	roop_times=0
	while :
	do
		case "${roop_times}" in
			"0") 
				page_nation_cmd=""
				;;
			*)
				page_nation_cmd="--data-urlencode \"pagination_token=${next_token}\""
				;;
		esac
		reqest_json=$(\
			bash -c "${baseRequesCmd} \
			${page_nation_cmd}" \
			)
		over_retweet_reqest=$(\
			echo "${reqest_json}" \
			| jq '[.data[]]' \
			| jq 'map(select( .public_metrics.retweet_count >= '${minRetweetCount}' '${operator}'  .public_metrics.impression_count >= '${impressionCount}' '${operator}' .public_metrics.like_count >= '${minLikeCount}'))'\
		)

		case "${over_retweet_reqest}" in
			"null" ) break;;
		esac
		case "${roop_times}" in
			"0") 
				TOTAL_TWEETS_JSON_LIST="${over_retweet_reqest}"
				;;
			*)
				TOTAL_TWEETS_JSON_LIST="$(\
					jq -n '{ data: [ inputs ] | add }.data' \
						<(echo  "${TOTAL_TWEETS_JSON_LIST}" ) \
						<(echo  "${over_retweet_reqest}" )\
					)"
				;;
		esac
		next_token=$(echo "${reqest_json}" | jq -r .meta.next_token)
		case "${next_token}" in
			"null" ) break;;
		esac
		echo -n '#'
		roop_times=$((${roop_times} + 1))

	done <<- END
	$STR
	END
	echo ""
}

max_retweet_url_launch(){
	case "${1:-}" in
		"re") ;;
		*) return ;;
	esac
	ret_id=$(\
			echo "${TOTAL_TWEETS_JSON_LIST}" \
					| jq   -r '. | map({id: .id, tw: .text, re: .public_metrics.retweet_count, imp: .public_metrics.impression_count, like: .public_metrics.like_count}) |  sort_by(.imp) | .[-1].id '
	) 
	launchTweetUrl="${TWEET_BASE_URL}${ret_id}"
	echo ${launchTweetUrl}
	am broadcast \
		-a "com.puutaro.commandclick.url.launch" \
		--es url "${launchTweetUrl}"
	local exec_url_load_finished_path="$(dirname $0)/system/url/urlLoadFinished"
	local first_load_finished_con=$(cat "${exec_url_load_finished_path}")
	while :
	do
		sleep 1
		local second_load_finished_con=$(cat "${exec_url_load_finished_path}")
		case "${second_load_finished_con}" in
			"${first_load_finished_con}") ;;
			*) break ;;
		esac
	done
	retweet_js_path="$(dirname $0)/exec_retweet.jsx"
	retweet_js_con="$(\
		cat "${retweet_js_path}" \
			| sed 's/^\/\/.*//' \
			| sed 's/^[\t ]*\/\/.*//' \
			| tr '\n' ' ' \
	)"
	am broadcast \
		-a "com.puutaro.commandclick.url.launch" \
		--es url "javascript:(function() { ${retweet_js_con} })();"
	exit 0
}

echo_total_total_tweets_json_list(){
	local double_quote="DOUBLE_QUOTE"
	echo "${TOTAL_TWEETS_JSON_LIST}" \
		| jq   -r '. | map({tw: .text, re: .public_metrics.retweet_count, imp: .public_metrics.impression_count, like: .public_metrics.like_count, url: "cmdclickLeastTaga href='${double_quote}''${TWEET_BASE_URL}'\(.id)'${double_quote}' cmdclickGreatTagurlcmdclickLeastTag/acmdclickGreatTag"}) |  sort_by(.imp) | .[] ' \
		| awk '{
			if($0 == "}" || $0 == "{") next
			gsub(/^  */, "", $0)
			gsub("\x22", "", $0)
			gsub("\x5C\x5Cn", " ", $0)
			sub(/^tw:/, "")
			gsub("'${double_quote}'", "\x22")
			if($0 ~ /^url: /) {
				sub(/^url: /, "")
				print " "$0
				print ""
				next
			}

			printf " "$0
		 }'
}

jq_package_installer
create_total_tweets_json_list
max_retweet_url_launch \
	"${1:-}"
echo_total_total_tweets_json_list


# | to_entries[]|"\(.key): \"\(.value)\""

# ' .[]| . + .public_metrics| del(.public_metrics) | {text, retweet_count} | map(text, retweet_count)'
# | {text, retweet_count} | map(.)'
# | jq ' .[]| . + .public_metrics| del(.public_metrics)' 
# # ' . | map({text: .text, public_metrics: public_metrics.retweet_count})' 
# | jq '.[] | {text, public_metrics}' | 



# echo "${over_retweet_reqest}" | jq -n '[inputs|.[]]'
# | jq '. |= .+'${over_retweet_reqest}' ' 


# --data-urlencode "pagination_token=b26v89c19zqg8o3fqk42at1dnhdyibdsp8jst5kz37la5" \
