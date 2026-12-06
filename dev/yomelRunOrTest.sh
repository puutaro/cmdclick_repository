#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=TEST!RUN!BUILD!runCmd"
setVariableTypes="detailSwitch:CB=ON!OFF"
setVariableTypes="testPkg:STXT="
setVariableTypes="testFunc:STXT="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=yomelRunOrTest.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=BUILD
testPkg=
testFunc=
detailSwitch=OFF
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
working_dir="$HOME/Desktop/share/shell/os_goods/yomel"

cd "${working_dir}"

go generate ./...
case "${testPkg}" in
	"") testPkg="./..." 
	;;
esac
case "${testFunc}" in
	"") testFunc=".*" 
	;;
esac
detailOption=""
case "${detailSwitch}" in
	ON) detailOption="-v" 
	;;
esac
testCmd="${testCmd} -cover -count=1"
case "${mode}" in
	"TEST")
		yomel \
			--log \
			--no-live-stdout \
			--no-live-stderr \
			// "yomel go test" \
			-c "go test" \
			-a "${testPkg}" \
			-oRunFunc "run" \
			-vFuncName "${testFunc}" \
			-oCoverage cover \
			-oTestCount count \
			-vOneTimeNoCash 1 \
			-aOptOnDetail "${detailOption}"


		# ${testCmd}
		# go test ${testFile} -cover -count=1
		;;
	"RUN")
		# export YOMEL_ENABLE_TEE=1

			# export ENV_YOMEL_LIGHT_COLOR_MODE=1
			# export YOMEL_TOML_PATH="/home/xbabu/Desktop/share/shell/os_goods/yomel/.yoml/log.toml"
			export YOMEL_LIGHT_COLOR_MODE=1
			# export YOMEL_ENABLE_TEE=1
	
			# 			--bg-color "lightGray>darkGray" \
			# --title-comment-color "red" \
			# --comment-color "red>green" \
			# --color "blue>red" \

			# 			--comment-color "azure" \
			go run ./cmd/yomel \
			title "list home dir con by smart"\
			--color "blue" \
			--log \
			stage "list bellow home directory" \
			-cmd ls \
			--argTargetDir "${HOME}" \
			--log-filter "shuf | head -5 | sort" \
			--err-log-filter "shuf | head -5 | sort" \
			stage "newline to tab" \
			-cmd tr \
			--argRepSrc '\n' \
			--argRepDst '\t'

			# 			--log \
			# stage "paste browser image binary" \
			# -cmd "xdotool"\
			# -svc key \
			# --optText a \
			# --valTestVal aaa \
			# --argPaste --n "ctrl+v"

			exit 0
		yomel \
			stage "run yomel like script" \
			-cmd "go run ./cmd/yomel " \
			--arg "stage" \
			--arg "list directory" \
			--svc ls \
			--lop gen \
			--lop direct
		exit 0
			go run ./cmd/yomel \
			--gen \
			--direct \
			stage "list directory" \
			-cmd ls \
			--argTargetDir "${HOME}"
		exit 0
		go run ./cmd/yomel \
			--log \
			--direct \
			stage  "stage"  \
			-cmd "echo" \
			-svc "cc" \
			-act "1stage" \
			--arg "--aabb" \
			--arg --n '1>&2' \
			stage "test" \
			-cmd ls
			# stage  "stag21"  \
			# -cmd "sed" \
			# --arg --s "s/stage/STAGE/" 
			# --opt e \
			# --val --s "s/stage/STAGE/" 

			# --arg --s "s/stage/STAGE/" 
			# "aa"\
			# -cmd ls \
			# --opt l \
			# --arg 
		exit 0	
			--help
		exit 0
		# go run ./cmd/yomel \
		# 	stage "test echo" \
		# 	-cmd echo \
		# 	--arg aabb \
		# 	stage "henka  aa" \
		# 	-cmd sed \
		# 	--op e \
		# 	--arg --s 's/aa/AAA/'
		# exit 0
		# go run ./cmd/yomel \
		# 	--log \
		# 	--logFilter "sed 's/^/prefix_'" \
		# 	stage "echo "\
		# 	-cmd echo \
		# 	--arg "aaa" 
		# exit 0
		go run ./cmd/yomel \
			--err-log-filter "grep sed" \
			stage "echo "\
			--log-filter "grep aa" \
			-cmd echo \
			--arg "aaa" \
			stage "aws cmmand" \
			-cmd aws \
			--err-log-filter "grep aws" \
			--opt a \
			--val --s 'aaa' \
			--opt b \
			--val --s 'bbb' \
			--lop c \
			--arg --s awsawsaws1 \
			--arg --s awsawsaws2 \
			\
			-svc a3api \
			--opt e \
			--val --s 'eeee' \
			--opt f \
			--val --s 'ffff' \
			--arg --s "svcsvcsvc1" \
			--arg --s "svcsvcsvc2" \
			\
			-act list-objects \
			--lop s \
			--val --s 'sss' \
			--lop t \
			--val --n 'ttt' \
			--arg "agagagaga1" \
			--arg "agagagaga2" \
			stage "sed"\
			-cmd sed \
			--opt e \
			--arg "/aa/bb/" 
			# | less -R

			# go run ./cmd/yomel \
			# 	stage "ls" \
			# 	-cmd ls \
			# 	--opt l \
			# 	stage "add prefix" \
			# 	-cmd sed \
			# 	--opt e \
			# 	--arg --s 's/aa/bb/' \
			# 	stage "add prefix2" \
			# 	-cmd sed \
			# 	--opt e \
			# 	--value \
			# 	--s \
			# 	's/aa/bb/' \
			# 	--opt e \
			# 	--value --s 's/cc/bb/' \
			# 	stage "aws cmmand" \
			# 	-cmd aws \
			# 	--svc a3api \
			# 	--opt e \
			# 	--value --s 'aaa' \
			# 	--act list-objects \
			# 	--lopt s \
			# 	--value -s 'ccc' \
			# 	| less -R
				;;
	"BUILD")
		set -ue
		# mockgen -source libs/maker/tsvToRepVarMap.go -destination ./mocks/mock_tsvToRepVarMap.go
		# bash "/home/xbabu/Desktop/share/android/cmds/repbash/testdata/normal/shell/launch.sh"
		# yomel \
		# 	--log \
		# 	stage "build" \
		# 	-cmd "echo " \
		# 	--val yomel \
		# 	stage "build2" \
		# 	-cmd "sed" \
		# 	--arg --n 's/bui/BUI/'
		yomel \
			--log \
			// "build" \
			-c "go build" \
			-o o \
			-v yomel \
			-a ./cmd/yomel
		yomel \
			--log \
			// "add exec permision" \
			-c "sudo chmod" \
			-aAddExuecute +x \
			-a yomel
		sudo cp \
			-av yomel /usr/local/bin/

		# time ./repbash \
		# 		"${0}" \
		# 		-s \
		# 			'${REPLACE_VARIABLE_TABLE_TSV_PATH}' \
		# 		-a "aa=vv1" "cc=vv2"
		;;
	# "RUN")
		# mockgen -source libs/maker/tsvToRepVarMap.go -destination ./mocks/mock_tsvToRepVarMap.go
		# bash "/home/xbabu/Desktop/share/android/cmds/repbash/testdata/normal/shell/launch.sh"
		# go run ./cmd/yomel
		# time ./repbash \
		# 		"${0}" \
		# 		-s \
		# 			'${REPLACE_VARIABLE_TABLE_TSV_PATH}' \
		# 		-a "aa=vv1" "cc=vv2"
		# ;;
	runCmd)
		/home/xbabu/Desktop/share/shell/os_goods/yomel/yomel \
			stage "test echo" \
			-cmd echo \
			--arg aabb \
			stage "henka  aa" \
			-cmd sed \
			--op e \
			--arg --s 's/aa/AAA/'

		;;
esac
