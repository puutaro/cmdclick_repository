#!/bin/bash

### Please write bellow with shell script


set -ueo pipefail

PROC_NAME=""
BROWSER_WINDOW_NAME=""
BROWSER_CMD=""
DRY_RUN="OFF"
read_args(){
	local STR=""
	while (( $# > 0 ))
	do
	case "${1}" in
		--browser-window-name)
			BROWSER_WINDOW_NAME="${2}"
			shift
			;;
		--proc-name)
			PROC_NAME="${2}"
			shift
			;;
		--browser-cmd)
			BROWSER_CMD="${2}"
			shift
			;;
		--dry-run)
			DRY_RUN=ON
			;;
		-*)
			yomel \
				stage "no exist optoin exit" \
				-cmd echo \
				--arg "no exist option: ${1}"
			exit 1
			;;
	esac
	shift
	done
}
read_args "${@}"

case "${BROWSER_WINDOW_NAME}" in
"")
		echo "blank BROWSER_WINDOW_NAME"
		exit 1
		;;
esac
case "${PROC_NAME}" in
"")
		echo "blank PROC_NAME"
		exit 1
		;;
esac
case "${BROWSER_CMD}" in
"")
		echo "blank BROWSER_CMD"
		exit 1
		;;
esac
export DISPLAY=:0
export XAUTHORITY="${HOME}/.Xauthority"
export YOMEL_LIGHT_COLOR_MODE=1
export YOMEL_ENABLE_TEE=1

readonly GEMINI_DIR_PATH="${HOME}/d_pkg/gemini"
cd "${GEMINI_DIR_PATH}"

readonly fannel_dir_path=$(
	yomel \
		stage "make fannel dir path" \
		-cmd dirname \
		--argSelfPath "${0}"
)
readonly posts_dir_path="${fannel_dir_path}/posts"
readonly talk_style_path="${posts_dir_path}/talk_style.txt"
readonly TALK_STYLE_CON="$(
	yomel \
		title "get talk style con" \
		stage "output talk style txt" \
		-cmd cat \
		--argPath "${talk_style_path}"\
		stage "delete blank line" \
		-cmd sed \
		--arg --s '/^$/d'
	)"
readonly CUR_POST_DIR_PATH=$(
	yomel \
		title "random select post dir path" \
		stage "show post dirs" \
		-cmd find \
		--argTargetDirPath "${posts_dir_path}" \
		--opt maxdepth \
		--val 1 \
		--opt mindepth \
		--val 1 \
		--opt type \
		--valOnlyDir d \
		stage "shuf post dirs" \
		-cmd shuf \
		stage "select top 1" \
		-cmd head \
		--optTop1 1
)

readonly post_files=$(
	yomel \
		stage "show post files" \
		-cmd find \
		--argPostDirPath "${CUR_POST_DIR_PATH}" \
		--opt type \
		--valOnlyFile f
)

readonly design_con=$(
	yomel \
		title "get design con" \
		stage "pass post file con" \
		-cmd echo \
		--arg "${post_files}" \
		stage "get desgin path" \
		-cmd grep \
		--optRegex E \
		--arg "design$" \
		stage "output design con" \
		-cmd xargs \
		--arg --n "cat"
)

get_grep_paths(){
	local grepPrefix="${1}"
	yomel \
		title "get ${grepPrefix} file dir" \
		stage "pass design con" \
		-cmd echo \
		--arg "${design_con}" \
		stage "grep by ${grepPrefix}" \
		-cmd grep \
		--optRegex E \
		--arg "^${grepPrefix}/" \
		stage "make ${grepPrefix} dir path" \
		-cmd sed \
		--argPutPrefix --s 's|^|'${CUR_POST_DIR_PATH//\//\\\/}'/|'
}

readonly text_grep_paths=$(
	get_grep_paths \
		"text"
)

POST_TEXT=""
for  text_dir_path in ${text_grep_paths}
do
	yomel \
		--direct \
		stage "filled check" \
		-cmd "test" \
		--optFilled n \
		--argTarget "${POST_TEXT}" \
	&& {
		POST_TEXT+=$'\n';
	} || e=$?
	con=$(\
		yomel \
			title "output each text contents" \
			stage "show txt files" \
			-cmd find \
			--argPostDirPath "${text_dir_path}" \
			--opt maxdepth \
			--val 1 \
			--opt mindepth \
			--val 1 \
			--opt type \
			--valOnlyFile f \
			--optFilterFileName name \
			--val '*.txt' \
			stage "shuffle text path" \
			-cmd shuf \
			stage "get top1 text path" \
			-cmd head \
			--optTop1 1 \
			stage "extract text" \
			-cmd xargs \
			--argExtractText --n cat\
			stage "remove double quote for later cmd" \
			-cmd sed \
			--argRemoveDoubleQuote --s 's/"//g'\
		)
		talk_style="$(
			yomel \
				title "get talk style" \
				stage "pass talk style con" \
				-cmd echo \
				--arg "${TALK_STYLE_CON}" \
				stage "shuffle talk style" \
				-cmd shuf \
				stage "get top1" \
				-cmd head \
				--optTop1 1
		)"
		set +e
		ai_con=$(
			timeout --kill-after=5s 120s \
				yomel \
					--direct \
					title "re-make text by ai without double quote" \
					stage "Convert gemini like sentence for x algorizm" \
					-cmd gemini \
					--lop model\
					--val gemini-2.5-flash \
					--lop prompt \
					--arg "Output only the rewritten sentence in ${talk_style} style  within 240 characters, with no extra commentary, introduction, or options, Text: ${con}" \
					stage "remove double quote for later cmd" \
					-cmd sed \
					--argRemoveDoubleQuote --s 's/"//g'
		)
		signal=$?
		set -e
		yomel \
			--direct \
			stage "is exist ai con" \
			-cmd test \
			--argBase "${signal}" \
			--optBlank eq \
			--argSuccess --n 0 \
		&& 	yomel \
			--direct \
			stage "ai text filled" \
			-cmd test \
			--optFilled n \
			--argTarget "${ai_con}" \
		&& {
			POST_TEXT+="${ai_con}"
			continue
		} || true
		POST_TEXT+="${con}"
done
readonly yomel_repo_url="https://github.com/puutaro/yomel"
readonly free_max_posts_limit="240"
POST_TEXT=${POST_TEXT:0:${free_max_posts_limit}}$'\n'$'\n'"${yomel_repo_url}"
readonly POST_TEXT


yomel \
	stage "pass if post_test filled" \
	-cmd test \
	--optHowFilled n \
	--arg "${POST_TEXT}" \
	||{
		echo "post_text is blank ${POST_TEXT}"
		 exit 1;
		}

readonly url_encode_text=$(
	yomel \
		stage "url encode from post text by trim until 240 re: url is 32 str" \
		-cmd jq \
		--optTrimBothendDoubleQuote r \
		--optStartFromNullIput n \
		--lopPassAsArg arg \
		--valArgName x \
		--argInputText "${POST_TEXT}" \
		--argExecUrlEncode --s '$x|@uri' \
)


readonly x_up_url="https://x.com/intent/tweet?text="
readonly post_url="${x_up_url}${url_encode_text}"
# ${BROWSER_CMD} \
# 	"${post_url}" &2>/dev/null &
yomel \
	--no-live-stdout \
	--no-live-stderr \
	stage "launch post by browser" \
	-cmd ${BROWSER_CMD} \
	--argPostUrl "${post_url}" \
	&
yomel \
	stage "wait browser launch" \
	-cmd sleep \
	--argWaitSec 10

fucus_browser(){
	yomel \
		--log \
		stage "focus browser" \
		-cmd wmctrl \
		--optID i \
		--optActive a \
		--arg "$(
			yomel \
				title "get window id" \
				stage "show window class list" \
				-cmd wmctrl \
				--optAddClassName x \
				--optWindowList l \
				stage "grep by window class name" \
				-cmd grep \
				--argClassName "${BROWSER_WINDOW_NAME}" \
				stage "get recent window from window list" \
				-cmd tail \
				--optLast1 1 \
				stage "get only first widindow id row" \
				-cmd awk \
				--argFirstRow --s '{print $1}'
		)"
	}

insert_image(){
	local image_dir_paths=$(
		get_grep_paths \
			"image"
	)
	local right_extend="right"
	local image_paths=""
	for  image_dir_path in ${image_dir_paths}
	do
		yomel \
			--direct \
			stage "filled check" \
			-cmd "test" \
			--optFilled n \
			--argTarget "${image_paths}" \
		&& {
			image_paths+=$'\n';
		} || e=$?
		image_path_val=$(\
			yomel \
				title "output each text contents" \
				stage "show txt files" \
				-cmd find \
				--argPostDirPath "${image_dir_path}" \
				--opt maxdepth \
				--val 1 \
				--opt mindepth \
				--val 1 \
				--opt type \
				--valOnlyFile f \
				--argStartBracket --s '(' \
				--optFilterFileName name \
				--val '*.png' \
				--optOr o \
				--optFilterFileName name \
				--val '*.jpeg' \
				--optOr o \
				--optFilterFileName name \
				--val '*.jpg' \
				--argEndBracket --s ')' \
				stage "remove right.image extend" \
				-cmd grep \
				--optExcludeRegex vE \
				--val "${right_extend}\.png|${right_extend}\.jpeg|${right_extend}\.jpg" \
				stage "shuffle image" \
				-cmd shuf \
				stage "get top1" \
				-cmd head \
				--optTop1 1
			)
	done
	image_paths+="${image_path_val}"
	local image_path_val2=$(
		yomel \
			title "convert to second image path" \
			stage "pass src image path" \
			-cmd echo \
			--arg "${image_path_val}" \
			stage "subsitute left.imge extend to right.imege extend" \
			-cmd sed \
			--optGeneralRegex E \
			--arg --s 's/left(\.[a-z]+)$/'${right_extend}'\1/'
		)
	yomel \
		--direct \
		stage "if exist image" \
		-cmd test \
		--optIsExitFile f \
		--arg "${image_path_val2}" \
	&&	yomel \
		--direct \
		stage "if not duplicate image" \
		-cmd test \
		--argBase "${image_path_val}" \
		--argIsExitFile --n '!=' \
		--arg "${image_path_val2}" \
	&& {
		image_paths+=$'\n';
		image_paths+="${image_path_val2}";
	} || true
	paste_image_to_paste(){
		local image_path="${1}"
		yomel \
			--direct \
			stage "judge image path exist" \
			-cmd test \
			--optFileExist f \
			--argImagePath "${image_path}" \
		|| return
		local image_type=""
		image_type=$(
			yomel \
				title "make image type" \
				stage "path image path" \
				-cmd echo \
				--arg "${image_path}" \
				stage "extract extend" \
				-cmd sed \
				--argExtractExtend --s 's/.*\.//' \
				stage "convert jpg to jpeg" \
				-cmd sed \
				--argSubstitute --s 's/jpg/jpeg/' \
				stage "put image/" \
				-cmd sed \
				--argSubstitute --s 's/^/image\//'
		) || exit 1

		yomel \
			title "register image binary to clipboard" \
			--direct \
			stage "convert path to uri" \
			-cmd echo \
			--optNoLastNewline n \
			--argURI "file://$(realpath "${image_path}")" \
			stage "register image binary to clipboard" \
			-cmd xclip \
			--opt selection \
			--val --n clipboard \
			--optType t \
			--valImagePath "text/uri-list"
		# | bash
	}

	for image_path in ${image_paths}
	do
		yomel \
			--direct \
			stage "cotinue if image is blank" \
			-cmd test \
			--optIsBlank z \
			--arg "${image_path}" \
		&& {
			continue
		} || true
		paste_image_to_paste \
			"${image_path}"
		fucus_browser
		yomel \
			stage "wait browser focus" \
			-cmd sleep \
			--argSecond 2
		yomel \
			stage "paste browser image binary" \
			-cmd "xdotool"\
			-act key \
			--argPaste --n "ctrl+v"
	done

	yomel \
		--log \
		stage "wait until paste image" \
		-cmd sleep \
		--argSecond 2
}

readonly probablity=2
readonly rnd_for_image_judge=$(
	yomel \
		stage "gen random num for imag insert judge" \
		-cmd echo \
		--argRnd "$(($RANDOM % ${probablity}))"\
)
yomel \
	--direct \
	stage "image insert judge" \
	-cmd test \
	--argRnd "${rnd_for_image_judge}" \
	--optEqual eq \
	--argJudgeNum 0 \
&& {
	insert_image;
} || e=$?

yomel \
	--log \
	stage "check DRY_RUN ON" \
	-cmd test \
	--argBaseStr "${DRY_RUN}" \
	--argEqual --n = \
	--argON ON \
	&& {
		exit 0
	} || e=$?

fucus_browser
yomel \
	stage "wait browser launch" \
	-cmd sleep \
	--argWaitSec 2


yomel \
	--log \
	stage "push post by return" \
	-cmd xdotool \
	-act key \
	--argPush --n "ctrl+Return"

yomel \
	stage "wait until finish posting" \
	-cmd sleep \
	--argSecond 2

yomel \
	title "Kill not need browser" \
	stage "pass lower case borwser name" \
	-cmd kill \
	--optSIGKILL 9 \
	--argProcIDs $(
		yomel \
			stage "show proc ids" \
			-cmd pgrep \
			--argBrowserProcName "${PROC_NAME}"
	)

# xclip -selection clipboard -t image/png -i /path/to/image.png
