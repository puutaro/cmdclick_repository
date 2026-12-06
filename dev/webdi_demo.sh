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
scriptFileName=webdi_demo.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


● list
 
      echo "${ini_file_list}" \
          | webdi \
            list \
            --keep \
            --keep-excludes "esc" \
            --window-icon "${CMDCLICK_WINDOW_ICON_PATH}" \
            --title="${WINDOW_TITLE}" \
            --delimiter $'\t' \
            --header-lines=1 \
            --with-nth 1 \
            ${hiddenOption} \
            --x ${x_position} \
            --y ${y_position} \
            --width "${scale_display_width}" \
            --height "${scale_display_height}" \
            --font-size ${CMDCLICK_LIST_FONT_SIZE} \
            --borders=${CMDCLICK_LIST_PADDING} \
            --cycle \
            --id=${CMDCLICK_MACHINE_ID} \
            --execute "w:open_editor {2}/{1}" \
            --execute "v:${pasteCmd}" \
            --exec-quit "e:${EDIT_CODE}:echo -e \"{1}\t{2}\" > '${CMDCLICK_VALUE_SIGNAL_FILE_PATH}'" \
            --exec-quit "k:${DESCRIPTION_EDIT_CODE}:echo -e \"{1}\t{2}\" > '${CMDCLICK_VALUE_SIGNAL_FILE_PATH}'" \
            --exec-quit "m:${MOVE_CODE}:echo -e \"{1}\t{2}\" > '${CMDCLICK_VALUE_SIGNAL_FILE_PATH}'" \
            --exec-quit "i:${INSTALL_CODE}:echo -e \"{1}\t{2}\" > '${CMDCLICK_VALUE_SIGNAL_FILE_PATH}'" \
            --exec-quit "q:${ADD_CODE}:echo -e \"{1}\t{2}\" > '${CMDCLICK_VALUE_SIGNAL_FILE_PATH}'" \
            --exec-quit "d:${DELETE_CODE}:echo -e \"{1}\t{2}\" > '${CMDCLICK_VALUE_SIGNAL_FILE_PATH}'" \
            --exec-quit "c:${CHDIR_CODE}:echo -e \"{1}\t${CMDCLICK_APP_DIR_PATH}\" > '${CMDCLICK_VALUE_SIGNAL_FILE_PATH}'" \
            --exec-quit "p:${SETTING_CODE}:echo -e \"{1}\t{2}\" > '${CMDCLICK_VALUE_SIGNAL_FILE_PATH}'" \
            --reload "s:export IMPORT_CMDCLICK_VAL=1 && . ${IMPORT_PATH_EXEC_CMDCLICK} && . ${IMPORT_PATH_INPUT_GUI} && exec_inc && reload_cmd" \
            --reload "a:export IMPORT_CMDCLICK_VAL=1 && . ${IMPORT_PATH_EXEC_CMDCLICK} && . ${IMPORT_PATH_INPUT_GUI} && exec_dec && reload_cmd" \
            --reload "r:export IMPORT_CMDCLICK_VAL=1 && . ${IMPORT_PATH_EXEC_CMDCLICK} && . ${IMPORT_PATH_INPUT_GUI} && reload_cmd" \


● form


    webdi \
      form \
        --title="${WINDOW_TITLE}" \
        --window-icon="${WINDOW_ICON_PATH}" \
        --item-separator=''\
        --center \
        --scroll \
        --font-size ${CMDCLICK_FORM_FONT_SIZE} \
        --borders=${CMDCLICK_FORM_PADDING} \
        --height=${CENTER_SCALE_DISPLAY_HEIGHT} \
        --width=${CENTER_SCALE_DISPLAY_WIDTH} \
        --id="description${CMDCLICK_MACHINE_ID}" \
        --field="${guid_sentence}":TXT "${desctiption_before_edit}" \
        --quit-gui \
