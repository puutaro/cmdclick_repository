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
terminalOutputMode=REFLASH_AND_FIRST_ROW
terminalFontZoom=115
onUpdateLastModify=ON
historySwitch=INHERIT
urlHistoryOrButtonExec=INHERIT
terminalFontColor=
terminalColor=
terminalFontColor=
setVariableTypes="minRetweetCount:NUM=!0..100!1"
setVariableTypes="impressionCount:NUM=!0..100!1"
setVariableTypes="appealHour:NUM=!1..100!1"
setVariableTypes="minLikeCount:NUM=!0..100!1"
setVariableTypes="operator:CB=or!and"
setVariableTypes="terminalFontZoom:NUM=1..1000!1"
setVariableTypes="maxTweetLaunch:BTN="
beforeCommand=
afterCommand=
scriptFileName=twitter_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
searchWord=減税
minRetweetCount=
minLikeCount=
impressionCount=43
appealHour=6
maxTweetLaunch="bash '$0' re"
operator=and
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


bearer_token="AAAAAAAAAAAAAAAAAAAAAFijlQEAAAAAHGC8DSURO9SXWq61zaY5DzEJF3Q%3Dup7ocC4heLB6L3hMw0IvZKWOoNcpMp4eYTSDIQ689JiBSzFfXL"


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
	--header 'Authorization: Bearer ${bearer_token}'"

set -ue


STR=""
roop_times=0
total_tweets_json_list=""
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
			total_tweets_json_list="${over_retweet_reqest}"
			;;
		*)
			total_tweets_json_list="$(\
				jq -n '{ data: [ inputs ] | add }.data' \
					<(echo  "${total_tweets_json_list}" ) \
					<(echo  "${over_retweet_reqest}" )\
				)"
			;;
	esac
	next_token=$(echo "${reqest_json}" | jq -r .meta.next_token)
	case "${next_token}" in
		"null" ) break;;
	esac
	echo roop_times ${roop_times}
	roop_times=$((${roop_times} + 1))

done <<- END
$STR
END

case "${1:-}" in
	"re")
# curl -i -X GET "https://api.twitter.com/2/users/me" \
#      -H "Authorization: Bearer ${bearer_token}"
#      exit 0
# 		curl --location --request GET 'https://api.twitter.com/2/users/me' \
# 			--header 'Authorization: Bearer '${bearer_token}''
# 		exit 0
# --header 'Authorization: Bearer $TOKEN'
# 		curl -GET "https://api.twitter.com/2/users/me" \
# 			--header 'Authorization: Bearer '${bearer_token}''
# 		exit 0
		# curl --request GET \
		# 	"https://api.twitter.com/2/users/by?usernames=hoperstep,twitterapi,adsapi&user.fields=created_at&expansions=pinned_tweet_id&tweet.fields=author_id,created_at" \
		# 	--header 'Authorization: B"arer '${bearer_token}''
		tweetBaseUrl="https://twitter.com/redirect/status/"
		# echo 'json={
		#     "tweet_id" : "1466948088728518659",
		# }' > ret.json
		# curl --request POST \
		# 	"https://api.twitter.com/2/users/884484914/retweets/ret.json" \
		# 	--header 'Authorization: Bearer '${bearer_token}''
		exit 0
		ret_id=$(\
				echo "${total_tweets_json_list}" \
						| jq   -r '. | map(.id) | .[-1] '\
		) 
		launchTweetUrl="${tweetBaseUrl}${ret_id}"
		am broadcast -a "com.puutaro.commandclick.url.launch" --es url "${launchTweetUrl}"
# 		ret_json=$(\
# 			echo "${total_tweets_json_list}" \
# 					| jq   -r '. | map(.) | .[-1] '\
# 		)
		
# 		echo "${ret_json}" > ${ret_id}.json
		# curl --request POST \
		# 	"https://api.twitter.com/2/statuses/retweet/${ret_id}" \
		# 	--header 'Authorization: Bearer '${bearer_token}''
		# curl --request POST \
		# 	"https://api.twitter.com/2/statuses/retweet/${ret_id}.json" \
		# 	--header 'Authorization: Bearer '${bearer_token}''
		exit 0
		;;
esac


echo "${total_tweets_json_list}" \
| jq   -r '. | map({tw: .text, re: .public_metrics.retweet_count, imp: .public_metrics.impression_count, like: .public_metrics.like_count}) |  sort_by(.imp) | .[] ' \
| awk '{
	if($0 == "}" || $0 == "{") next
	gsub(/^  */, "", $0)
	gsub("\x22", "", $0)
	gsub("\x5C\x5Cn", " ", $0)
	if($0 ~ /^like:/) {
		print " "$0
		print ""
		next
	}

	printf " "$0
 }'
# | to_entries[]|"\(.key): \"\(.value)\""

# ' .[]| . + .public_metrics| del(.public_metrics) | {text, retweet_count} | map(text, retweet_count)'
# | {text, retweet_count} | map(.)'
# | jq ' .[]| . + .public_metrics| del(.public_metrics)' 
# # ' . | map({text: .text, public_metrics: public_metrics.retweet_count})' 
# | jq '.[] | {text, public_metrics}' | 



# echo "${over_retweet_reqest}" | jq -n '[inputs|.[]]'
# | jq '. |= .+'${over_retweet_reqest}' ' 


# --data-urlencode "pagination_token=b26v89c19zqg8o3fqk42at1dnhdyibdsp8jst5kz37la5" \
