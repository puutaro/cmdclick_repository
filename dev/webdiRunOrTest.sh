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
scriptFileName=webdiRunOrTest.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=BUILD
testPkg=
testFunc=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
working_dir="$HOME/Desktop/share/shell/os_goods/webdi"

cd "${working_dir}"

go generate ./...
case "${testPkg}" in
	"") testCmd="go test ./... -cover -count=1"
	;;
	*) 
		testCmd="go test ${testPkg} -run ${testFunc} -cover -count=1"
	;;
esac

pkill -9 webdi
case "${mode}" in
	"TEST")
		echo "${testCmd}" | aku iro
		${testCmd}
		# go test ${testFile} -cover -count=1
		;;
	"RUN")
		set -ue
		yomel \
			--direct \
			// "wails build" \
			-c "wails build"  \
			-o tags \
			-v "webkit2_41" \
			--o clean \
			-o ldflags \
			-v "-s -w"
		# go build -o webdi ./
		webdi_path="./build/bin/webdi"
		yomel \
			// "add executable to building binary" \
			-c "sudo chmod" \
			-aExecutabe --n '+x' \
			-aTargetBinary "${webdi_path}" 
		set +e
		./build/bin/webdi \
			form \
			--font-size 20 \
			--borders 20 \
			--state-bg-color "#747cabf0" \
			--rev-state-bg-color \
			--field "bb":CB "bb1!bb2!bb3" \
			--field "aa":TXT aa1

		# echo -e "aa\nbb\ndd" \
		# 	| ./build/bin/webdi \
		# 		list \
		# 		--font-size 20 \
		# 		--text "TOTLEAER" \
		# 		--font-color "#ff0000" \
		# 		--font-stroke-color black \
		# 		--font-stroke-width 1 
		exit 0



		id="fewate"
		yomel \
			--log \
			// "exec webdi" \
			-c "./build/bin/webdi form" \
			-a --n "
					--id '${id}' \
					--title 'Command Click' \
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
			// "wails build" \
			-c "wails build"  \
			-o tags \
			-v "webkit2_41"

		;;	
	"BUILD")
		yomel \
			--direct \
			// "wails build" \
			-c "wails build"  \
			-o tags \
			-v "webkit2_41" \
			--o clean \
			-o ldflags \
			-v "-s -w"
		# go build -o webdi ./
		webdi_path="./build/bin/webdi"
		yomel \
			// "add executable to building binary" \
			-c "sudo chmod" \
			-aExecutabe --n '+x' \
			-aTargetBinary "${webdi_path}" 
		yomel \
			/// "install webdi" \
			// "pass password" \
			-c echo \
			-aPassword 1621 \
			// "cp usr local bin" \
			-c "sudo cp" \
			-oArchiveVisual vf \
			-aSrcPath "${webdi_path}" \
			-aDestPath "/usr/local/bin/webdi"
		;;
	runCmd)
		/home/xbabu/Desktop/share/shell/os_goods/yomel/yomel \
			// "test echo" \
			-c echo \
			-a aabb \
			// "henka  aa" \
			-c sed \
			-o e \
			-a --s 's/aa/AAA/'

		;;
esac
