#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=TEST!RUN!GEN!BUILD!runCmd"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=guiguiRunOrTest.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=BUILD
testPkg=
testFunc=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
working_dir="$HOME/Desktop/share/shell/os_goods/guigui"

cd "${working_dir}"

go generate ./...
case "${testPkg}" in
	"") testCmd="go test ./... -cover -count=1"
	;;
	*) 
		testCmd="go test ${testPkg} -run ${testFunc} -cover -count=1"
	;;
esac
case "${mode}" in
	"TEST")
		echo "${testCmd}" | aku iro
		${testCmd}
		# go test ${testFile} -cover -count=1
		;;
	"RUN")
		# yomel \
		# 	--direct \
		# 	stage "run form sub cmd in gugui by golang" \
		# 	-cmd "wails dev" \
		# 	--opt tags \
		# 	--val webkit2_41 \
		# 	--opt appargs \
		# 	--val  "form --width 800 --height 600 --x 1000 --y 0  --button ok:0 --field='TextTXT1:TXT' --field='TextTXT:TXT' --field='TextTXT:CB' --field=btn:FBTN --field='num1:NUM'  text1  text2 'AA!BB'  'echo aa'  '5!1..10!1'"
			#  --field='TextTXT:TXT' text2  --field='TextTXT:CB' 'AA!BB' --field=btn:FBTN 'echo aa' --field='num1:NUM' '5!1..10!1' --button ok:0
		# exit 0
		set -ue
		yomel \
			--direct \
			stage "wails build" \
			-cmd "wails build"  \
			--opt tags \
			--val "webkit2_41" \
			--lop clean \
			--opt ldflags \
			--val "-s -w"
		# go build -o guigui ./
		guigui_path="./build/bin/guigui"
		yomel \
			stage "add executable to building binary" \
			-cmd "sudo chmod" \
			--argExecutabe --n '+x' \
			--argTargetBinary "${guigui_path}" 
		set +e
		yomel \
			--log \
			stage "exec guigui" \
			-cmd "./build/bin/guigui" \
			-act form \
			--arg --n "--title 'Command Click' \
					--text 'Please edit' \
					--borders 20 \
					--font-size 20 \
					--center --width 800 \
					--height 600 \
					--x 1000 \
					--y 0  \
					--separator=$'\t' \
					--button Edit:2 \
					--button Cancel:1 \
					--button OK:0   \
					--field='TextTXT1:TXT' \
					--field='TextTXT:TXT' \
					--field='TextTXT:CB' \
					--field=btn:FBTN \
					--field='num1:NUM'  \
					--field='filleFl:FL'  \
					--field='dirDir:DIR'  \
					--field='LBLfejwarjeo:LBL'  \
					text1  text2 'AA!BB'  'echo aa'  \
					'5!1..10!1' \
					'/home/xbabu/startup.sh' \
					'/home/xbabu/Desktop/share/shell/os_goods/open_linux' \
					
					"
			# --lop width \
			# --val 800 \
			# --lop height \
			# --val 600 \
			# --lopXposition x \
			# --val 1000 \
			# --lopYposition y \
			# --val 0 )
		echo $?
		echo "##"
		exit 0
		# yomel \
		# 	stage "run form sub cmd in gugui by golang" \
		# 	-cmd "go run" \
		# 	--opt tags \
		# 	--val webkit2_41 \
		# 	--arg . \
		# 	-svc form
				;;
	GEN)
		yomel \
			--log \
			--no-live-stdout \
			--no-live-stderr \
			stage "wails build" \
			-cmd "wails build"  \
			--opt tags \
			--val "webkit2_41"

		;;	
	"BUILD")
		yomel \
			--direct \
			stage "wails build" \
			-cmd "wails build"  \
			--opt tags \
			--val "webkit2_41" \
			--lop clean \
			--opt ldflags \
			--val "-s -w"
		# go build -o guigui ./
		guigui_path="./build/bin/guigui"
		yomel \
			stage "add executable to building binary" \
			-cmd "sudo chmod" \
			--argExecutabe --n '+x' \
			--argTargetBinary "${guigui_path}" 
		yomel \
			title "install guigui" \
			stage "pass password" \
			-cmd echo \
			--argPassword 1621 \
			stage "cp usr local bin" \
			-cmd "sudo cp" \
			--optArchiveVisual vf \
			--argSrcPath "${guigui_path}" \
			--argDestPath "/usr/local/bin/guigui"
		;;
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
