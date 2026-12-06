#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=ON
beforeCommand=
afterCommand=
scriptFileName=git_comp_ini.sh
### SETTING_SECTION_END

UP='\033[1A'
DOWN='\033[1B'
AUTO_COMMAND="autocommand"
REPEAT_COMMAND="REPEAT_COMMAND"
AUTO_COMP_TAB="TTTTTTAAAAAABBBBB"
INSERT_SUBCMD=""

git_add(){
str_val="git add"
while true 
do
    local selected 
    local sed_str_val=$(echo "${str_val}" | sed 's/\//\/\//g')
    read selected < <(LANG="ja_JP.UTF-8" git status -s | grep -v "\->" \
        | fzf  --cycle --preview "echo \"${str_val}\" | sed 's/   /\n/g' " \
        --preview-window 'top:40%:wrap' \
        | awk -F" " '{for(i=2;i<NF;i++) {printf("%s%s",$i,OFS=" ")} print $NF}')
    case "${selected}" in "") break;;esac
    str_val+='   "'${selected//\"/}'"'
done  << END
$STR
END
echo "${str_val}"
}
export -f git_add

fetch_cursor_position() {
  local pos
  IFS='[;' read -p $'\e[6n' -d R -a pos -rs || echo "failed with error: $? ; ${pos[*]}"
  echo "${pos[1]} ${pos[2]}"
  IFS=$' \n'
}

clear_this_line(){
        printf '\r'
        cols="$(tput cols)"
        for i in $(seq "$cols"); do
                printf ' '
        done
        printf '\r'
}


open_editor(){
    local extend="$(echo "${1}" | rga -o "\.[a-zA-Z0-9]{0,20}$" )"
    local path=$(echo ${1} | sed "s/\~/\t$(eval "echo ${HOME}" | sed 's/\//\\//g')/" | cut -f2)
    if [ "${extend}" == ".kt" ] || [ "${extend}" == ".proto" ]  ; then 
        open -a idea "${path}"
    elif [ "${extend}" == ".py" ] || [ -n "$(echo "${extend}" | rga "sonnet")" ]  || [ "${extend}" == ".kts" ]; then 
        code "${path}"
    else 
        subl "${path}"; 
    fi
}
export -f open_editor

sed_home=$(echo "${HOME}" | sed 's/\//\/\//g')
export sed_home=${sed_home}
total_dir_list=("${HOME}/Desktop/share/workspace/" "${HOME}/cmdclick")
exclude_list=("| rga -v monorepo/node_modules" "| rga -v flywheel/cdk8s" "| rga -v monorepo/kubernetes" "| rga -v monorepo/tools/" "| rga -v monorepo/bin/" "| rga -v monorepo/rules/" "| rga -v monorepo/.git" "|  rga -v gitattributes" "| rga -v github" "| rga -v monorepo/bazel-bin" "| rga -v monorepo/.devcontainer/" "| rga -v monorepo/.github" "| rga -v monorepo/.ijwb" "| rga -v monorepo/.vscode" "| rga -v monorepo/bazel-monorepo" "| rga -v monorepo/bazel-out" "| rga -v monorepo/bazel-testlogs" "| rga -v monorepo/externals" "| rga -v flywheel/cdk8s" "| rga -v monorepo/.devcontainer" "| rga -v monorepo/.github" "| rga -v monorepo/.ijwb/" "| rga -v monorepo/.idea/" "| rga -v monorepo/.vscode/" "| rga -v monorepo/bazel-bin" "| rga -v monorepo/bazel-monorepo" "| rga -v monorepo/bazel-out" "| rga -v monorepo/bazel-testlogs")

git_pull(){
    local origin_blanch="$(\
        cat /dev/stdin | awk '{
            gsub(/^[ \t]+/, "", $0)
            gsub(/[ \t]+$/, "", $0)
            print $0
    }')"
    local cur_blanch="$(git rev-parse --abbrev-ref HEAD)"
    case "${cur_blanch}" in
        "master") ;;
        *) 
            echo git pull origin "${origin_blanch}"
            return
            ;;
    esac
    case "${origin_blanch}" in
        "master") 
            echo git pull origin master
            ;;
        *)
            echo "forbiden branch pull in master" >&2
            exit 0
            ;;
    esac
}
export -f git_pull
#  | xargs -I{} echo git pull origin \"{}\"
get_cmd(){
    echo -e "
    git checkout\tgit branch && rm -rf $(pwd)/.git/index.lock \trm -rf $(pwd)/.git/index.lock && git branch | fzf  --cycle | xargs -I{} echo git checkout \"{}\"
    git status\tgit status && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && echo \"git status\"
    git diff\tgit status && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && echo \"git diff\"
    git add\tgit status && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && git_add
    git commit\tgit status && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && echo \"git commit\" | fzf --cycle | xargs -I{} echo \"{}\"
    git push\tgit branch && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && git branch | grep '^*' | fzf  --cycle | sed 's/^\*\ //' | xargs -I{} echo git push origin \"{}\"
    git pull\tgit branch -r | rga -v \"[A-Z0-9]{1,100}\" && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && git branch -r | rga -v \"[A-Z0-9]{1,100}\" | fzf  --cycle | sed \"s/origin\//\ /\" | git_pull
    git stash apply\tgit stash list && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && git stash list | nl | fzf   --cycle | cut -f1 | xargs -I{} expr {} - 1 | xargs -I{} echo git stash apply stash@\{{}\}
    git stash save\tgit stash list && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && echo ${AUTO_COMMAND} git stash save \"\$(git rev-parse --abbrev-ref HEAD): \$(date '+%Y_%m%d_%H%M'):\"
    git stash clear\tgit stash list && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock &&  echo git stash clear | fzf --cycle | xargs -I{} echo \"{}\"
    git stash drop\tgit stash list && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && git stash list | nl | fzf   --cycle | cut -f1 | xargs -I{} expr {} - 1 | xargs -I{} echo git stash drop stash@\{{}\}
    git log --oneline\tgit log --oneline && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && echo \"git log --oneline\"
    git reset\tgit status && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && echo \"git reset\"
    git cmd\tgit status && rm -rf $(pwd)/.git/index.lock\trm -rf $(pwd)/.git/index.lock && echo ${REPEAT_COMMAND} 
    " | sed '$d' | sed '/^$/d'
}

function main() {
    while true; do
        local selected
        IFS=$'\t' read -r -a selected < <(
            get_cmd \
            | sed '/^$/d' \
            | fzf  \
                --delimiter $'\t' \
                --cycle \
                --with-nth 1 \
                --preview 'eval {2}' \
                --preview-window=wrap "$@" \
        ) 
        echo "selected: ${selected}"
        [ ${#selected[@]} -lt 2 ] && return 130
        [ $? -eq 1 ] &&  [ -z "${selected[2]}" ]  && break; 
        if [ -n "$(echo "${selected[2]}" | rga "${REPEAT_COMMAND}")" ];then
            cmd_roop=1
            while true 
            do
                #cmd=$(echo "${selected[2]}" | sed 's/\ /\t/' | sed 's/\ /\t/' | cut -f3)
                last_cmd=$(bash -c "${selected[2]}" | sed 's/'${REPEAT_COMMAND}'//' | sed 's/\ //')
                INSERT_SUBCMD="git"
                read -p "${last_cmd} ${INSERT_SUBCMD} :> " -e input
                last_cmd="${last_cmd} ${input}"
                case "${input}" in "q") exit 0;; esac
                last_cmd="${INSERT_SUBCMD} ${input}"
                echo "${last_cmd}"
                echo ---
                eval "${last_cmd}"
                echo "bash ${0}" >> $HOME/.bash_history
                echo "${last_cmd}" >> $HOME/.bash_history
                case "${cmd_roop}" in "0") break ;;esac
            done
        elif [ -n "$(echo "${selected[2]}" | rga "${AUTO_COMMAND}")" ];then
            #cmd=$(echo "${selected[2]}" | sed 's/\ /\t/' | sed 's/\ /\t/' | cut -f3)
            last_cmd=$(bash -c "${selected[2]}" | sed 's/'${AUTO_COMMAND}'//' | sed 's/\ //')
            read -p "${last_cmd} :> " -e input
            echo "${last_cmd} ${input}"
            echo ---
            ${last_cmd} ${input}
            echo "bash ${0}" >> $HOME/.bash_history
            echo "${last_cmd} ${input}" >> $HOME/.bash_history
        else 
            cmd="${selected[2]}"
            last_cmd=$(bash -c "${cmd}")
            echo "${last_cmd}"
            echo ---
            eval "${last_cmd}"
            echo "bash ${0}" >> $HOME/.bash_history
            echo "${last_cmd}" >> $HOME/.bash_history
            wait
        fi
        clear_this_line
        local input_message="type Enter / q : "
        printf "\e[34;1m%s\n\e[m" "${input_message}"
        printf "$UP$UP"
        local posi=($(fetch_cursor_position))
        tput cup ${posi[0]} ${#input_message}
        read -e -n1 input
        if [ "${input}" == "q" ] || [ "${input}" == $'\e' ];then 
            local posi=($(fetch_cursor_position))
            tput cup ${posi[0]} 0
            break
        fi
    done
}
main "$@"


# clear_this_line
# local input_message="type Enter / ESC : "
# printf "\e[34;1m%s\n\e[m" "${input_message}"
# printf "$UP$UP"
# local posi=($(fetch_cursor_position))
# tput cup ${posi[0]} ${#input_message}
# read -n1 input
# if [ "${input}" == "q" ] || [ "${input}" == $'\e' ];then 
#     local posi=($(fetch_cursor_position))
#     tput cup ${posi[0]} 0
#     break
# fi

#read -p 'kubectl --context opal-staging -n siebold :> ' input 
    # kubectl --context opal-staging -n siebold [CMD]\tkubectl --context opal-staging -n siebold service\tgit stash clear \
    # kubectl --context opal-staging -n siebold [CMD]\tkubectl --context opal-staging -n siebold pods\tgit stash clear \
# edit usrlocalbin file\tcd ${HOME}/Downloads/usrlocalbin && fd -t f . .\tcd ${HOME}/Downloads/usrlocalbin && fd -t f . . | fzf  --cycle  --preview='cat {}' | xargs -I{} subl \"{}\"
#     edit cmdclick file\tcd ${HOME}/cmdclick && fd -t f . .\tcd ${HOME}/cmdclick && fd -t f . . | fzf  --cycle  --preview='cat {}' | sd '^\.' '${HOME}/cmdclick' | xargs -I{} subl \"{}\"
#     edit kotlin file\tcd ${HOME}/Desktop/share/workspace/flywheel-jp/monorepo && find -t f . . | rga -E -e \"kt$\" -e \"java$\"\tcd ${HOME}/Desktop/share/workspace/flywheel-jp/monorepo && fd -t f . . | rga -E -e \".kt$\" -e \".java$\" | fzf --cycle --preview='echo {};echo'';cat {}' --preview-window='wrap,right:40%' | xargs -I{} open /Applications/idea.app \"{}\"
#     edit proto file\tcd ${HOME}/Desktop/share/workspace/flywheel-jp/monorepo && fd -t f . . | rga -E \".proto$\" \tcd ${HOME}/Desktop/share/workspace/flywheel-jp/monorepo && fd -t f . . | rga -E \".proto$\" | fzf --cycle --preview='echo {};echo'';cat {}' --preview-window='wrap,right:40%' | xargs -I{} open -a idea \"{}\"
#     edit python file\tcd ${HOME}/Desktop/share/workspace/flywheel-jp/monorepo && fd -t f | rga -E -e \".py$\" -e \"sonnet$\" \tcd ${HOME}/Desktop/share/workspace/flywheel-jp/monorepo && fd -t f | rga -E -e \".py$\" -e \"sonnet$\" | fzf --cycle --preview='echo {};echo'';cat {}' --preview-window='wrap,right:40%' | xargs -I{} code \"{}\"
