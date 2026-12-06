#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=remove!install!launch!push_and_view"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=admin_thema_in_hugo.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=launch
themeName=ananke
hugoDirPath=/home/haumi/デスクトップ/share/move2images_svc/move2images_pages
gitUrl=https://github.com/theNewDynamic/gohugo-theme-ananke.git
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue


cd "${hugoDirPath}"
e=""
exec_remove(){
	if [ -z  "${themeName}" ];then
		echo "themeName not found: ${themeName}"
		exit 1
	fi
	git submodule deinit -f themes/${themeName}
	git rm -f themes/${themeName}
	rm -rf .git/modules/themes/${themeName}
	echo remove ok
}
exec_install(){
	if [ -z  "${themeName}" ];then
		echo "themeName not found: ${themeName}"
		exit 1
	fi
	if [ ! -d  "${hugoDirPath}" ];then
		echo "hugoDirPath not found: ${hugoDirPath}"
		exit 1
	fi
	local status_code="$(curl -o /dev/null -w '%{http_code}\n' -s "$gitUrl")"
	if [ "${status_code}" -eq 200 ]\
		 || [ "${status_code}" -eq 301 ];then
		 :
	else
		echo "gitUrl not found: ${gitUrl}"
		exit 1
	fi
	if [ -z "$(echo "$gitUrl" | grep "github")" ];then
		echo "url not githubs: ${gitUrl}"
		exit 1
	fi

	git submodule add --force "${gitUrl}" themes/${themeName} || e=$?
	local toml_path="${hugoDirPath}/hugo.toml"
cat <<EOF > "${toml_path}"
baseURL = 'https://puutaro.github.io/move2images/'
languageCode = 'ja'
theme = 'ananke'

[markup]
  [markup.goldmark]
    [markup.goldmark.renderer]
      unsafe = true  # HTML許可設定

EOF
}

exec_launch(){
	sleep 1 \
	&& brave-browser "http://localhost:1313/move2images/" &
	hugo server	
}
add_and_push(){
	git add $(ls | grep -v public | tr '\n' ' ') || e=$!
	git commit -m "change $(git status -s | rev | cut -d " " -f1 | rev | grep -vE '^\.' | tr '\n' ' ')"
	git push origin master
}

output_log(){
	local dispatchYmlName="gh-pages.yml"
	local runUrl=$(\
		gh run list \
			--workflow="${dispatchYmlName}" \
			--limit 1 \
			--json url\
			| jq -r '.[0].url' \
	)
	brave-browser "${runUrl}"
	aku iro -i "https://puutaro.github.io/move2images/"
}





case "${mode}" in
	remove)
		exec_remove
	;;
	install)
		exec_install
		;;
	launch)
		exec_launch
		;;
	push_and_view)
		add_and_push
		sleep 3 | pv
		output_log
		;;
esac
