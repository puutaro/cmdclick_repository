#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=create_extra_show.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
# convert "/home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/mask.png" \
# -background white -alpha remove -alpha off \
# "/home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/mask1.png"
#  convert \
#  	"/home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/bk_bk.png" \
#  	"/home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/mask1.png" \
#  	-compose copyopacity \
#  	-composite /home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/result.png
# exit 0
#  convert "/home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/mask.png" \
#   -fuzz XX% -fill white -opaque black /home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/newimage.jpg
# exit 0
#  convert \
#  	"/home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/bk_bk.png" \
#  	"/home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/mask.png" \
#  	-compose copyopacity \
#  	-composite /home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/result.png
# exit 0
#  convert "/home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/mask.png" \
# 	-fuzz 100% -alpha on  \
# 	-transparent black \
# 	-opaque '#000000FF' \
# 	"/home/xbabu/Desktop/share/android/cc_gif/extra_show_temp/mask1.png"

# exit 0

readonly repo_dir="/home/xbabu/Desktop/share/android/cc_gif"
readonly extra_show_dir="${repo_dir}/extra_show"
readonly extra_show_temp_dir="${repo_dir}/extra_show_temp"
rm -rf "${extra_show_temp_dir}"
mkdir -p "${extra_show_temp_dir}"
readonly extra_show_bk_png_dir="${repo_dir}/extra_show_bk"
rm -rf "${extra_show_bk_png_dir}"
mkdir -p "${extra_show_bk_png_dir}"
readonly extra_show_fg_png_dir="${repo_dir}/extra_show_fg"
rm -rf "${extra_show_fg_png_dir}"
mkdir -p "${extra_show_fg_png_dir}"
readonly extra_show_bk_gif_dir="${repo_dir}/extra_show_bk_gif"
readonly extra_show_bk_gif_path="${extra_show_bk_gif_dir}/${RANDOM}.gif"
rm -rf "${extra_show_bk_gif_dir}"
mkdir -p "${extra_show_bk_gif_dir}"
readonly extra_show_fg_gif_dir="${repo_dir}/extra_show_fg_gif"
readonly extra_show_fg_gif_path="${extra_show_fg_gif_dir}/${RANDOM}.gif"
rm -rf "${extra_show_fg_gif_dir}"
mkdir -p "${extra_show_fg_gif_dir}"
readonly src_walls_dir="${extra_show_dir}/src_wall"
readonly image_width=1000
readonly image_height=2000
readonly delay=80
readonly quality=100
readonly scale="${image_width}x${image_height}"
# readonly src_wall_height=
readonly src_walls_png=$(\
	find "${src_walls_dir}" \
	-maxdepth 1 -type f \
	| shuf | head -1\
)
readonly src_wall_width=$(identify -format '%w' "${src_walls_png}")
readonly src_wall_height=$(identify -format '%h' "${src_walls_png}")


transToWhite(){
	local src_png="${1}"
	local gen_png="${2}"
	convert ${src_png} \
		-background white \
		-alpha remove -alpha off \
		"${gen_png}"
}

maskingByWhite(){
	local bk_png="${1}"
	local mask_png="${2}"
	local gen_png="${3}"
	 convert \
	 	"${bk_png}" \
	 	"${mask_png}" \
	 	-compose copyopacity \
	 	-composite "${gen_png}"
}


masking(){
    local srcImagePath="${1}"
    local maskImagePath="${2}"
    local outImagePath="${3}"
    convert ${srcImagePath} -matte "${maskImagePath}" \
  	-compose DstIn -gravity center -composite "${outImagePath}"
}


rnd_flip_frop(){
	local src_path="${1}"
	local gen_path="${2}"
	local lnd=$(( ${RANDOM} % 3))
	case ${lnd} in
		0)  convert -flip "${src_path}" "${gen_path}" 
			;;
		1)  convert -flop "${src_path}" "${gen_path}" 
			;;
		2)  
			local temp_path="${extra_show_temp_dir}/png.png"
			convert -flip "${src_path}" "${temp_path}" 
			convert -flop "${temp_path}" "${gen_path}" 
			;;
	esac
}

make_bk_pngs(){
	for i in $(seq 1 3)
	do
		local rnd_crop_x_posi=$((${RANDOM} % $(( ${src_wall_width} - ${image_width} ))))
		local rnd_crop_y_posi=$((${RANDOM} % ${image_height}))
		local mask_png_path="${extra_show_temp_dir}/mask.png"
		convert "${src_walls_png}" \
			-crop ${image_width}x${image_height}+${rnd_crop_x_posi}+${rnd_crop_y_posi} \
			"${mask_png_path}"
		local bk_png_path="${extra_show_temp_dir}/bk_bk.png"
		convert \( -size ${image_width}x${image_height} gradient:#5ae0dc-#5ae0dc \) \
			 "${bk_png_path}"
		rnd_flip_frop \
			"${mask_png_path}" \
			"${mask_png_path}"
		local src_mask_png_path="${extra_show_temp_dir}/${i}_src.png"
		transToWhite \
			"${mask_png_path}" \
			"${src_mask_png_path}"
		# convert "${mask_png_path}" \
		# 	-negate "${src_mask_png_path}"
		local png_path="${extra_show_bk_png_dir}/${i}.png"
		maskingByWhite \
			"${bk_png_path}" \
			"${src_mask_png_path}" \
			"${png_path}"
		 convert "${png_path}" -channel A -threshold 15%  "${png_path}"	
	done
}

make_fg_pngs(){
	for i in $(seq 1 3)
	do
		local rnd_crop_x_posi=$((${RANDOM} % $(( ${src_wall_width} - ${image_width} ))))
		local rnd_crop_y_posi=$((${RANDOM} % ${image_height}))
		local mask_png_path="${extra_show_temp_dir}/mask.png"
		convert "${src_walls_png}" \
			-crop ${image_width}x${image_height}+${rnd_crop_x_posi}+${rnd_crop_y_posi} \
			"${mask_png_path}"
		local fg_png_path="${extra_show_temp_dir}/fg_fg.png"
		convert \( -size ${image_width}x${image_height} gradient:#0a6161-#0a6161 \) \
			 "${fg_png_path}"
		rnd_flip_frop \
			"${mask_png_path}" \
			"${mask_png_path}"
		local src_mask_png_path="${extra_show_temp_dir}/${i}_src.png"
		transToWhite \
			"${mask_png_path}" \
			"${src_mask_png_path}"
		convert "${src_mask_png_path}" \
			-negate "${src_mask_png_path}"
		local png_path="${extra_show_fg_png_dir}/${i}.png"
		maskingByWhite \
			"${fg_png_path}" \
			"${src_mask_png_path}" \
			"${png_path}"
		 convert "${png_path}" -channel A -threshold 15%  "${png_path}"	
	done
}

make_gif(){
	local png_args="${1}"
	local out_path="${2}"
	awk -v pngListArg="$(echo ${png_args})" \
	'BEGIN{
		printf "convert "
		printf "-delay '${delay}' "
		# printf " -delay 50 "
		printf "-loop 0 "
		printf pngListArg
		# printf " -morph 15 +append "
		printf " -quality '${quality}' "
		# printf "-coalesce -depth 4  -fuzz 2%  "
		printf " -coalesce "
		printf " -alpha set -dispose 2 "
		# printf "  -dispose previous "
		printf " -scale \x22'${scale}'\x22 "
		printf " \x22'${out_path}'\x22"
	}'  | bash
}

make_bk_pngs
make_gif \
	"$(find "${extra_show_bk_png_dir}" -maxdepth 1 -type f | sort\
		| sed -r 's/(.*)/"\1"/' )" \
	"${extra_show_bk_gif_path}"
make_fg_pngs
make_gif \
	"$(find "${extra_show_fg_png_dir}" -maxdepth 1 -type f | sort\
		| sed -r 's/(.*)/"\1"/' )" \
	"${extra_show_fg_gif_path}"
echo "${extra_show_bk_gif_path}"
# convert \( -size ${image_width}x${image_height} gradient:black-black \) \
#  "${extra_show_temp_dir}/rounded_Src.png"