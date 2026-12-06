#!/bin/bash

set -ue

get_audio_info(){
	local yt_url="${1}" 
	yt-dlp \
		-x -g -f bestaudio \
		--print "channel=%(channel)s${CMDCLICK_NEW_LINE}duration=%(duration>%H:%M:%S)s${CMDCLICK_NEW_LINE}title=%(title)s${CMDCLICK_NEW_LINE}"  \
		--skip-download  \
		"${yt_url}"	\
		| sed  '2s/^/streamingUrl=/' \
		| awk -v CMDCLICK_NEW_LINE="${CMDCLICK_NEW_LINE}" \
			'{
				gsub(CMDCLICK_NEW_LINE, "\n", $0)
				print $0
		}' \
		| awk -v CMDCLICK_NEW_LINE="${CMDCLICK_NEW_LINE}" \
			'{
				if($0 !~ /^duration=[0-9]{2}:[0-9]{2}:[0-9]{2}/){
					print $0
					next
				}
				datetime = gensub(/duration=([0-9]{2}:[0-9]{2}:[0-9]{2})/, "\\1", "1", $0)
				print "datetime "datetime
				toMiliSecCmd = "date --date=\x22"datetime"\x22 \x27+%s\x27"
				toMiliSecCmd | getline milisec
				print "duration="milisec
		}' | awk \
			-v con="$(cat)" \
			-v yt_url="${yt_url}" \
		'BEGIN {
			gsub(/\n/, "'${CMDCLICK_NEW_LINE}'", con)
			printf "%s\t%s", yt_url, con
		}'
}

get_audio_info \
	"${1}" \
	2>/dev/null
