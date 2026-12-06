#!/bin/bash

### Please write bellow with shell script


set -ueo pipefail

export PATH="/home/vubabu/.local/bin:$PATH"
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
				// "no exist optoin exit" \
				-c echo \
				-a "no exist option: ${1}"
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
export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"
export YOMEL_LIGHT_COLOR_MODE=1
export YOMEL_ENABLE_TEE=1

readonly GEMINI_DIR_PATH="${HOME}/d_pkg/gemini"
cd "${GEMINI_DIR_PATH}"

readonly fannel_dir_path=$(
	yomel \
		// "make fannel dir path" \
		-c dirname \
		-aSelfPath "${0}"
)
readonly posts_dir_path="${fannel_dir_path}/posts"
readonly talk_style_path="${posts_dir_path}/talk_style.txt"
readonly TALK_STYLE_CON="$(
	yomel \
		/// "get talk style con" \
		// "output talk style txt" \
		-c cat \
		-aPath "${talk_style_path}"\
		// "delete blank line" \
		-c sed \
		-a --s '/^$/d'
	)"
readonly CUR_POST_DIR_PATH=$(
	yomel \
		/// "random select post dir path" \
		// "show post dirs" \
		-c find \
		-aTargetDirPath "${posts_dir_path}" \
		-o maxdepth \
		-v 1 \
		-o mindepth \
		-v 1 \
		-o type \
		-vOnlyDir d \
		// "shuf post dirs" \
		-c shuf \
		// "select top 1" \
		-c head \
		-oTop1 1
)

readonly post_files=$(
	yomel \
		// "show post files" \
		-c find \
		-aPostDirPath "${CUR_POST_DIR_PATH}" \
		-o type \
		-vOnlyFile f
)

readonly design_con=$(
	yomel \
		/// "get design con" \
		// "pass post file con" \
		-c echo \
		-a "${post_files}" \
		// "get desgin path" \
		-c grep \
		-oRegex E \
		-a "design$" \
		// "output design con" \
		-c xargs \
		-a --n "cat"
)

get_grep_paths(){
	local grepPrefix="${1}"
	yomel \
		/// "get ${grepPrefix} file dir" \
		// "pass design con" \
		-c echo \
		-a "${design_con}" \
		// "grep by ${grepPrefix}" \
		-c grep \
		-oRegex E \
		-a "^${grepPrefix}/" \
		// "make ${grepPrefix} dir path" \
		-c sed \
		-aPutPrefix --s 's|^|'${CUR_POST_DIR_PATH//\//\\\/}'/|'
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
		// "filled check" \
		-c "test" \
		-oFilled n \
		-aTarget "${POST_TEXT}" \
	&& {
		POST_TEXT+=$'\n';
	} || e=$?
	con=$(\
		yomel \
			/// "output each text contents" \
			// "show txt files" \
			-c find \
			-aPostDirPath "${text_dir_path}" \
			-o maxdepth \
			-v 1 \
			-o mindepth \
			-v 1 \
			-o type \
			-vOnlyFile f \
			-oFilterFileName name \
			-v '*.txt' \
			// "shuffle text path" \
			-c shuf \
			// "get top1 text path" \
			-c head \
			-oTop1 1 \
			// "extract text" \
			-c xargs \
			-aExtractText --n cat\
			// "remove double quote for later cmd" \
			-c sed \
			-aRemoveDoubleQuote --s 's/"//g'\
		)
		talk_style="$(
			yomel \
				/// "get talk style" \
				// "pass talk style con" \
				-c echo \
				-a "${TALK_STYLE_CON}" \
				// "shuffle talk style" \
				-c shuf \
				// "get top1" \
				-c head \
				-oTop1 1
		)"
		set +e
		ai_con=$(
			timeout --kill-after=5s 120s \
				yomel \
					--direct \
					/// "re-make text by ai without double quote" \
					// "Convert gemini like sentence for x algorizm" \
					-c agy \
					--o model\
					-v "Gemini 3.5 Flash" \
					--o prompt \
					-a "Output only the rewritten sentence in ${talk_style} style  within 240 characters, with no extra commentary, introduction, or options, Text: ${con}" \
					// "remove double quote for later cmd" \
					-c sed \
					-aRemoveDoubleQuote --s 's/"//g'
		)
		signal=$?
		set -e
		yomel \
			--direct \
			// "is exist ai con" \
			-c test \
			-aBase "${signal}" \
			-oBlank eq \
			-aSuccess --n 0 \
		&& 	yomel \
			--direct \
			// "ai text filled" \
			-c test \
			-oFilled n \
			-aTarget "${ai_con}" \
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
	// "pass if post_test filled" \
	-c test \
	-oHowFilled n \
	-a "${POST_TEXT}" \
	||{
		echo "post_text is blank ${POST_TEXT}"
		 exit 1;
		}

readonly url_encode_text=$(
	yomel \
		// "url encode from post text by trim until 240 re: url is 32 str" \
		-c jq \
		-oTrimBothendDoubleQuote r \
		-oStartFromNullIput n \
		--oPassAsArg arg \
		-vArgName x \
		-aInputText "${POST_TEXT}" \
		-aExecUrlEncode --s '$x|@uri' \
)


readonly x_up_url="https://x.com/intent/tweet?text="
readonly post_url="${x_up_url}${url_encode_text}"
# ${BROWSER_CMD} \
# 	"${post_url}" &2>/dev/null &
yomel \
	--no-live-stdout \
	--no-live-stderr \
	// "launch post by browser" \
	-c ${BROWSER_CMD} \
	-aPostUrl "${post_url}" \
	&
yomel \
	// "wait browser launch" \
	-c sleep \
	-aWaitSec 10

fucus_browser(){
	yomel \
		--log \
		// "focus browser" \
		-c wmctrl \
		-oID i \
		-oActive a \
		-a "$(
			yomel \
				/// "get window id" \
				// "show window class list" \
				-c wmctrl \
				-oAddClassName x \
				-oWindowList l \
				// "grep by window class name" \
				-c grep \
				-aClassName "${BROWSER_WINDOW_NAME}" \
				// "get recent window from window list" \
				-c tail \
				-oLast1 1 \
				// "get only first widindow id row" \
				-c awk \
				-aFirstRow --s '{print $1}'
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
			// "filled check" \
			-c "test" \
			-oFilled n \
			-aTarget "${image_paths}" \
		&& {
			image_paths+=$'\n';
		} || e=$?
		image_path_val=$(\
			yomel \
				/// "output each text contents" \
				// "show txt files" \
				-c find \
				-aPostDirPath "${image_dir_path}" \
				-o maxdepth \
				-v 1 \
				-o mindepth \
				-v 1 \
				-o type \
				-vOnlyFile f \
				-aStartBracket --s '(' \
				-oFilterFileName name \
				-v '*.png' \
				-oOr o \
				-oFilterFileName name \
				-v '*.jpeg' \
				-oOr o \
				-oFilterFileName name \
				-v '*.jpg' \
				-aEndBracket --s ')' \
				// "remove right.image extend" \
				-c grep \
				-oExcludeRegex vE \
				-v "${right_extend}\.png|${right_extend}\.jpeg|${right_extend}\.jpg" \
				// "shuffle image" \
				-c shuf \
				// "get top1" \
				-c head \
				-oTop1 1
			)
	done
	image_paths+="${image_path_val}"
	local image_path_val2=$(
		yomel \
			/// "convert to second image path" \
			// "pass src image path" \
			-c echo \
			-a "${image_path_val}" \
			// "subsitute left.imge extend to right.imege extend" \
			-c sed \
			-oGeneralRegex E \
			-a --s 's/left(\.[a-z]+)$/'${right_extend}'\1/'
		)
	yomel \
		--direct \
		// "if exist image" \
		-c test \
		-oIsExitFile f \
		-a "${image_path_val2}" \
	&&	yomel \
		--direct \
		// "if not duplicate image" \
		-c test \
		-aBase "${image_path_val}" \
		-aIsExitFile --n '!=' \
		-a "${image_path_val2}" \
	&& {
		image_paths+=$'\n';
		image_paths+="${image_path_val2}";
	} || true
	paste_image_to_paste(){
		local image_path="${1}"
		yomel \
			--direct \
			// "judge image path exist" \
			-c test \
			-oFileExist f \
			-aImagePath "${image_path}" \
		|| return
		local image_type=""
		image_type=$(
			yomel \
				/// "make image type" \
				// "path image path" \
				-c echo \
				-a "${image_path}" \
				// "extract extend" \
				-c sed \
				-aExtractExtend --s 's/.*\.//' \
				// "convert jpg to jpeg" \
				-c sed \
				-aSubstitute --s 's/jpg/jpeg/' \
				// "put image/" \
				-c sed \
				-aSubstitute --s 's/^/image\//'
		) || exit 1

		yomel \
			/// "register image binary to clipboard" \
			--direct \
			// "convert path to uri" \
			-c echo \
			-oNoLastNewline n \
			-aURI "file://$(realpath "${image_path}")" \
			// "register image binary to clipboard" \
			-c xclip \
			-o selection \
			-v --n clipboard \
			-oType t \
			-vImagePath "text/uri-list"
		# | bash
	}

	for image_path in ${image_paths}
	do
		yomel \
			--direct \
			// "cotinue if image is blank" \
			-c test \
			-oIsBlank z \
			-a "${image_path}" \
		&& {
			continue
		} || true
		paste_image_to_paste \
			"${image_path}"
		fucus_browser
		yomel \
			// "wait browser focus" \
			-c sleep \
			-aSecond 2
		yomel \
			// "paste browser image binary" \
			-c "xdotool key"\
			-aPaste --n "ctrl+v"
	done

	yomel \
		--log \
		// "wait until paste image" \
		-c sleep \
		-aSecond 2
}

readonly probablity=2
readonly rnd_for_image_judge=$(
	yomel \
		// "gen random num for imag insert judge" \
		-c echo \
		-aRnd "$(($RANDOM % ${probablity}))"\
)
yomel \
	--direct \
	// "image insert judge" \
	-c test \
	-aRnd "${rnd_for_image_judge}" \
	-oEqual eq \
	-aJudgeNum 0 \
&& {
	insert_image;
} || e=$?

yomel \
	--log \
	// "check DRY_RUN ON" \
	-c test \
	-aBaseStr "${DRY_RUN}" \
	-aEqual --n = \
	-aON ON \
	&& {
		exit 0
	} || e=$?

fucus_browser
yomel \
	// "wait browser launch" \
	-c sleep \
	-aWaitSec 2


yomel \
	--log \
	// "push post by return" \
	-c "xdotool key" \
	-aPush --n "ctrl+Return"

yomel \
	// "wait until finish posting" \
	-c sleep \
	-aSecond 2

yomel \
	/// "Kill not need browser" \
	// "pass lower case borwser name" \
	-c kill \
	-oSIGKILL 9 \
	-aProcIDs $(
		yomel \
			// "show proc ids" \
			-c pgrep \
			-aBrowserProcName "${PROC_NAME}"
	)

# xclip -selection clipboard -t image/png -i /path/to/image.png
