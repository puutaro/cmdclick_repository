#!/bin/bash


backup_current_shell_file(){
    cat "${current_shell_file}" > "${CURRENT_SHELL_PATH}.bk"
}


substitute_h12_tag(){
    local cat_url="${1}"
    w3m "${cat_url}"
}
export -f substitute_h12_tag


input_url_con(){
    CURRENT_URL_CON=$(\
        cat "${CURRENT_SHELL_PATH}" \
        | sed \
            -n "/^${VAL_CMD_VARIABLE_START}/,/^${VAL_CMD_VARIABLE_END}/p" \
        | sed -e 's/'${VAL_BACKSLASH}'/\\/g' \
    )
    eval "${CURRENT_URL_CON}"
}


echo_reorder_url_con(){
    local CURRENT_URL="${1}"
    local CURRENT_URL_CON="${2}"
    echo "${CURRENT_URL_CON}" \
        | sed "/^${CURRENT_URL}=.*/d" \
        | sed "2i ${CURRENT_URL}=${!CURRENT_URL}" \
        | awk ' {
            if(\
                $0 !~ "^URL[0-9]*=" \
            ){
                print $0
                next
            }
            gsub("\t", "\\t", $0)
            sub("^URL[0-9]*=", "URL"NR-1"=\x22", $0)
            last_record_entry=$0"\x22"
            gsub("\x22\x22", "\x22", last_record_entry)
            if( \
                last_record_entry ~ "^URL[0-9]*=\x22$" \
            ) sub("\x22", "", last_record_entry)
            print last_record_entry
        }
        '
}


insert_ulr_con(){
    local CURRENT_URL_CON="${1//\\/${VAL_BACKSLASH}}"
    local insert_num=$(\
        sed \
            -n "/^${VAL_CMD_VARIABLE_START}$/=" \
                "${CURRENT_SHELL_PATH}"\
    )
    local insert_num_before=$(( ${insert_num} - 1 ))
    if [ -s "${CURRENT_SHELL_PATH}" ] \
        || [ ! -e "${CURRENT_SHELL_PATH}" ];then
        cat "${CURRENT_SHELL_PATH}" \
            > "${CURRENT_SHELL_PATH}.bk"
    fi
    sed \
        "/^${VAL_CMD_VARIABLE_START}$/,/^${VAL_CMD_VARIABLE_END}$/d" \
        -i "${CURRENT_SHELL_PATH}"
    echo "${CURRENT_URL_CON}"  \
        | sed "${insert_num_before}r /dev/stdin" \
            -i "${CURRENT_SHELL_PATH}"
}


echo_cmd_list(){
    echo -e "${CURRENT_URL_CON}" \
        | awk -F $'\t' '
        {
            if(\
                $0 ~ /^URL[0-9]*=$/ \
            ) next
            if($0 !~ /^URL[0-9]*=/){
                next
            }
            sub(/URL[0-9]*=/, "", $0)
            gsub("\x22", "", $0)
            if(!$2) $2 = $1
            if(!$3) $3 = "substitute_h12_tag \x27"$1"\x27"
            print "xdg-open \x22"$1"\x22 1>/dev/null 2>&1 & \t"$2"\t"$3
        }'
}


function main() {
    while true; do
        local selected
        input_url_con
        IFS=$'\t' read -r -a selected < <(
            echo_cmd_list \
                | sed '/^$/d' \
                | fzf  \
                    --delimiter $'\t' \
                    --cycle \
                    --with-nth 2 \
                    --preview '. '${IMPORT_FOR_URL_BASTER_PATH}' && eval {3}' \
                    --preview-window='wrap:right:60%' \
                    --bind alt-g:preview-up,alt-G:preview-page-up,alt-b:preview-down,alt-B:preview-page-down \
                    --bind "alt-c:execute(echo {1} | tr -d '\n' | sed -r 's/^(.*)\"(.*)\"(.*)/\2/' | xclip -selection c -i -f)" \
                    "$@" \
        ) 
        [ ${#selected[@]} -lt 2 ] \
            && return 130
        local cmd_source="${selected[0]}"
        [ $? -eq 1 ] \
            && [ -z "${cmd_source}" ] \
            && break; 
        backup_current_shell_file
        local selected_url=$(\
            echo "${cmd_source}" \
            | sed -r 's/^(.*)"(.*)"(.*)/\2/'\
        )
        CURRENT_URL=$(\
            echo "${CURRENT_URL_CON}" \
                | grep "${selected_url}" \
                | grep -oE "URL[0-9]*"\
        )
        CURRENT_URL_CON=$(\
            echo_reorder_url_con \
                "${CURRENT_URL}" \
                "${CURRENT_URL_CON}"\
        )
        insert_ulr_con \
            "${CURRENT_URL_CON}"
        local cmd=$(echo "${cmd_source}")
        local last_cmd="bash -c \"${cmd}\""
        echo "${last_cmd}"
        echo ---
        bash -c "${last_cmd}"
    done
}