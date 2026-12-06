#!//bin/bash


echo_greeding_base(){
draftUrlSrc="
https://mail.google.com/mail/?view=cm
fs=1
to=dev-all@welby-inc.com
su=【勤怠】北村_在宅勤務_$(date '+%m/%d')
"

draftUrl=$(\
	echo "${draftUrlSrc}" | awk '{
		gsub(/^[ \t]+/, "")
		gsub(/[ \t]+$/, "")
		if(!$0) next
		print $0
	}' | tr  '\n' '&' \
	| sed 's/\&$//'\
)

google-chrome \
		"${draftUrl}&body=${1}" >/dev/null 2>&1 &
}

get_current_time(){
	date '+%H:%M'
}
