#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="txtHeight:NUM=!1..100!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=text_to_logo.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
logoText=W
outPngName="logo.png"
bkGrad=
txtColor=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly curDir="$(dirname "${0}")"
readonly createRepoDir="${curDir}/createLogo"
readonly tempDir="${createRepoDir}/temp"
mkdir -p "${tempDir}"
readonly pngSrcDir="${createRepoDir}/pngSrc"
readonly bkPng="bk.png"
readonly decoPng="deco.png"
readonly bkMaskPng="bkMask.png"
readonly textPng="text.png"

readonly outPngName=$(\
    awk \
        -v outPngName="${outPngName}" \
    'BEGIN{
        outRawPngName = gensub(/(.*)\.[a-zA-Z]+$/, "\\1", "g", outPngName)
        extend = gensub(outRawPngName, "", "g", outPngName)
        if(!extend) extend = ".png"
        printf "%s%s", outRawPngName, extend
    }')
readonly outPng="${createRepoDir}/${outPngName}"

cd ${tempDir}



colorList="
    #00f3eb
    white
    black
    black
    red
    blue
    yellow
    #92f3ca
    #0c4d2b
    #db5116
    #109ab5
    #71dff5
    #9842f5
    #baff42
"
colorList=$(echo "${colorList}" | awk '{
    gsub(/^[ \t]+/, "", $0)
    gsub(/[ \t]+$/, "", $0)
    if(!$0) next
    print $0
}')

getColor(){
    local enforceWhite="${1:-}"
    local colorListLen="$(echo "${colorList}" | wc -l)"
    local rnd=$(( ${RANDOM} % colorListLen + 1))
    local innerColorList="${colorList}"
    case "${enforceWhite}" in
        "");;
        *) 
            local whiteNum=5
            rnd=$(( ${RANDOM} % colorListLen + 1 + ${whiteNum}))
            innerColorList=$(\
                cat \
                    <(echo "${innerColorList}") \
                    <(awk 'BEGIN{for(i=0;i<'${whiteNum}';i++){print "white"}}') \
            )
        ;;
    esac
    echo "${innerColorList}" | shuf | sed -n ${rnd}p
}

availableFontList="
    Lato-Semibold
    Lato-Semibold-Italic
    Segoe-UI-Semibold
    # Source-Code-Pro-Semibold
    DejaVu-Sans-Bold
"
availableFontList=$(echo "${availableFontList}" | awk '{
    gsub(/^[ \t]+/, "", $0)
    gsub(/[ \t]+$/, "", $0)
    if(!$0) next
    if($0 ~ /^#/) next
    print $0
}')

getFont(){
    local availableFontListLen="$(echo "${availableFontList}" | wc -l)"
    local rnd=$(( ${RANDOM} % availableFontListLen + 1))
    local innerAvailableFontList="${availableFontList}"
    echo "${innerAvailableFontList}" | shuf | sed -n ${rnd}p
}

masking(){
    local srcImagePath="${1}"
    local maskImagePath="${2}"
    local outImagePath="${3}"
    convert ${srcImagePath} -matte "${maskImagePath}" \
  -compose DstIn -gravity center -composite "${outImagePath}"
}


make_deco(){
    local decoMaskPngSrcCon=$(\
        find "${pngSrcDir}" -maxdepth 1 -mindepth 1 -type f  \
    )
    local decoColor="$(getColor)"
    local decoBk="decoBk.png"
    convert \( -size 50x50 -background none \) \
    -gravity center \
       \( xc:none  -define gradient:angle=${textGradientAngle} gradient:${decoColor}-${decoColor} \) \
       -gravity center \
       -composite "${decoBk}"

    local decoMaskPngSrcConLen="$(echo "${decoMaskPngSrcCon}" | wc -l )"
    local decoRnd=$(( ${RANDOM} % decoMaskPngSrcConLen + 1))
    local decoMaskPng=$(echo "${decoMaskPngSrcCon}" | shuf | sed -n ${decoRnd}p)
    local decoAngle=$(( ${RANDOM} % 360 ))
    local tempDecoMask="tempDecoMask.png"
    convert  -rotate "${decoAngle}" -background none "${decoMaskPng}"  "${tempDecoMask}"
    masking \
        "${decoBk}" \
        "${tempDecoMask}" \
        "${decoPng}"
}


make_text(){
   #  convert -size 400x100 xc:none -pointsize 36 -fill white -stroke blue -strokewidth 4 -gravity center \
   # -annotate +0+0 "Your Text Here" -blur 0x3 -stroke none -annotate +0+0 "Your Text Here" result.png
     local textMaskPng="textMsk.png"
    local txtFont="$(getFont)"
    local size="50x50"
    convert \( -size "${size}" -background transparent \) \
       -fill black -font "${txtFont}" -gravity center  caption:"${logoText}" \
       -gravity center \
        "${textMaskPng}"
   
    # convert "${textMaskShadowBodyPng}" \
    #  "${textMaskBodyPng}" \
    #   -gravity center   -composite \
    #   "${textMaskPng}"
      # -geometry -1+1
    local textGradientAngle=$(( ${RANDOM} % 360 ))
    case "${txtColor}" in
        "") txtColor=$(getColor "on")
            ;;
    esac

    local backPng="back.png"
    convert \( -size "${size}" -background none \) \
    -gravity center \
       \( \
            xc:none  \
                -define gradient:angle=${textGradientAngle} gradient:${txtColor}-${txtColor} \) \
       -gravity center \
       -composite "${backPng}"
    local textNoOutLinePng="textNoOutLine.png"
    masking \
        "${backPng}" \
        "${textMaskPng}" \
        "${textNoOutLinePng}"

    local textOutlinePng="text_outline.png"
    local rotateAngle="$(( ${RANDOM} % 5 - ${RANDOM} % 5 ))"
    convert \( -size "${size}" -background transparent \) \
       -fill $(getColor) -font "${txtFont}" -gravity center  caption:"${logoText}" \
       -draw "rotate -${rotateAngle} " -blur 0x1 \
       -gravity center \
        "${textOutlinePng}"
    convert \
        "${textOutlinePng}" \
         -gravity center \
        "${textNoOutLinePng}" \
       -gravity center \
       -composite "${textPng}"
}

make_bk(){
    local bkGradientAngle=$(( ${RANDOM} % 360 ))
    local bkRoundedSrcPng="bkRoundedSrc.png"
    case "${bkGrad}" in
        "") 
            bkGrad="$(getColor)-$(getColor)"
            ;;
    esac
    convert \( -size 50x50 -define gradient:angle=${bkGradientAngle} gradient:${bkGrad} \) \
     "${bkRoundedSrcPng}"
     
     # convert -size 500x500 xc:white PNG:- | convert - -draw 'circle 250,250 200,200' - | display
     echo --
    convert -size 50x50 xc:none PNG:- | convert - -draw 'circle 25,25 48,25'  "${bkMaskPng}"
    masking \
        "${bkRoundedSrcPng}" \
        "${bkMaskPng}" \
        "${bkPng}"
}
# convert rounded_Src.png -matte mask.png \
#   -compose DstIn -composite picture_with_rounded_corners.png

make_bk
make_deco
make_text

readonly outSrcPng="outSrc.png"
readonly mutiplyRnd="$(echo "scale=2; $((${RANDOM} % 100)) / 100" | bc )"
convert  \
    -gravity center \
    "${bkPng}" \
    \( "${decoPng}" -alpha set -background none -channel A -evaluate multiply ${mutiplyRnd} +channel \) \
    -composite "${textPng}" \
    -composite "${outPng}"
# masking \
#         "${outSrcPng}" \
#         "${bkMaskPng}" \
#         "${outPng}"
# echo "${outPng}"
exit 0



exit 0
convert \( -size 50x50 gradient:blue-red \) \
 rounded_Src.png
   exit 0

convert \( -size 50x50 -background none \) \
-gravity center \
   \( xc:none gradient:blue-red -fill '#00000080' -draw 'roundrectangle 0,0 50,50 25,25' \) \
   -fill white caption:"Yt" \
   -gravity center \
   -composite rounded_corners.png
   exit 0
convert \( -size 50x50 -background none \) \( -size 50x50  radial-gradient:white-black \) \( -size 50x50 xc:none -fill '#00000080' -draw 'roundrectangle 0,0 50,50 25,25' \)\
 -fill black caption:"Yt" -gravity center  -composite  outputFile.jpg
exit 0
convert \( -size 50x50 -background none \) -gravity center \
   \( xc:none gradient:blue-red -fill '#00000080' -draw 'roundrectangle 0,0 50,50 25,25' \) \
   -fill white caption:"Yt" \
   -composite rounded_corners.png
   exit 0
# convert -size 100x100 gradient:blue-red img25-s.jpg
convert -size 50x50 -background none  -gravity center \
   xc:none  -fill '#00000080'    -draw 'roundrectangle 0,0 50,50 25,25' \
   -fill white -define gradient:angle=20 gradient:blue-red caption:"Yt" \
   -composite rounded_corners.png
  exit 0
convert -size 50x50 -background none -gravity center \
   xc:none gradient:blue-red -fill '#00000080' -draw 'roundrectangle 0,0 50,50 25,25' \
   -fill white caption:"Yt" \
   -composite rounded_corners.png
  exit 0
convert \
    -size 50x50 \
    xc:lightblue \
    -font Bookman-DemiItalic \
    -pointsize 10 \
    -fill blue \
    -gravity center \
    -rotate 180 \
 -distort Arc '270 180' \
    -draw "text 0,0 'youtube'" \
    image.png


convert image.png image.svg
