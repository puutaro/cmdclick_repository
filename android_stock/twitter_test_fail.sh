#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ALWAYS
terminalSizeType=LONG
terminalOutputMode=REFLASH_AND_FIRST_ROW
setVariableTypes="minRetweetCount:NUM=!0..100!1"
setVariableTypes="impressionCount:NUM=!0..100!1"
setVariableTypes="minLikeCount:NUM=!0..100!1"
setVariableTypes="appealHour:NUM=!1..100!1"
setVariableTypes="appealHour:NUM=!1..100!1"
setVariableTypes="operator:CB=or!and"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=twitter_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
searchWord="減税"
minRetweetCount=0
impressionCount=1
minLikeCount=
appealHour=20
operator=and
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

sortScheme='.imp'
case "${minRetweetCount}" in
	"") minRetweetCount=0 ;;
esac
case "${impressionCount}" in
	"") impressionCount=0 ;;
esac
case "${minLikeCount}" in
	"") minLikeCount=0 ;;
esac

tweetBaseUrl="https://twitter.com/redirect/status/"
hashtag=$(\
	echo "${searchWord}" \
	| tr '#' '\n' \
	| tr '＃' '\n' \
	| sed '1d' \
	| sed 's/ .*//g' \
	| sed '/^$/d' \
	| head -n 1\
)

searchWord=${searchWord//"#${hashtag}"/}
searchWord=${searchWord//"＃${hashtag}"/}

baseRequesCmd="
curl -G \
	\"https://api.twitter.com/2/tweets/search/recent\" \
	--data-urlencode \"query=${searchWord//　/ }  -is:retweet\" \
	--data-urlencode \"tweet.fields=possibly_sensitive,referenced_tweets,withheld,entities,attachments,author_id,created_at,public_metrics,source\" \
	--data-urlencode \"start_time=\$(date -u +%Y-%m-%dT%H:%M:%SZ --date ''${appealHour}' hours ago')\" \
	--data-urlencode \"max_results=100\" \
	--header 'Authorization: Bearer AAAAAAAAAAAAAAAAAAAAAFijlQEAAAAA2Y%2FsoQTO4SSx4O0gWSd7n%2BYi04Y%3DZcAwHdqtbskObM7xFMlco0cTTzgRgJnA1qObpMZ5yS50urnJPw'"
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
			page_nation_cmd="--data-urlencode \"pagination_token=b26v89c19zqg8o3fqk42at1dnhdyibdsp8jst5kz37la5\""
			;;
	esac
	reqest_json=$(\
		bash -c "${baseRequesCmd} \
		${page_nation_cmd}" \
		)
	over_retweet_reqest=$(\
		echo "${reqest_json}" \
		| jq '[.data[]]' \
		| jq 'map(select( .public_metrics.retweet_count >= '${minRetweetCount}' '${operator}' .public_metrics.impression_count >= '${impressionCount}' '${operator}' .public_metrics.like_count >= '${minLikeCount}')) | {data: .} '\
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
	roop_times=$((${roop_times} + 1))
done <<- END
$STR
END

echo "${total_tweets_json_list}"  \
| jq  --exit-status -r '.data | map({tw: .text, re: .public_metrics.retweet_count, like: .public_metrics.like_count, imp: .public_metrics.impression_count, hashtags: (.entities | select(has("hashtags")) | .hashtags[] |= join(",") | .hashtags |= join(",") | "," + .hashtags + "," ), url: ("'${tweetBaseUrl}'" + (.id|tostring)) }) |  sort_by('${sortScheme}') | . | map({tw: .tw, re: .re, like: .like, imp: .imp, url: .url }) | .[] ' \
| awk '{
	if($0 == "}" || $0 == "{") next
	gsub(/^  */, "", $0)
	gsub("\x22", "", $0)
	gsub("\x5C\x5Cn", " ", $0)
	if($0 ~ /^re:/) {
		printf "\n "$0
		next
	}
	if($0 ~ /^url:/) {
		print " "$0
		print ""
		next
	}
	printf " "$0
 }'
