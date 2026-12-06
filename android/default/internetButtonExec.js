
/// LABELING_SECTION_START
// * terminalDo 
//   -> terminal screen select option (only shellScript)
//  - ONcmdclick terminal (default)
//  - TERMUX: termux terminal,
//  - OFF: no terminal(backend exec)
// * editExecute
//   -> is edit mode change
//  - NO is normal edit
//  - ONCE is one time edit and execute
//  - ALWAYS is always edit and execute
// * terminalSizeType
//   -> cmdclick terminal size option
//  - OFF: no adjust (default)
//  - LONG: LongSize
//  - SHORT: ShortSize
// * terminalOutputMode
//   -> decide output mode in cmdclick terminal (basically, only shellScript)
//  - NORMAL: normal terminal output (default)
//  - REFLASH: Before terminal output, screen resflesh
//  - REFLASH_AND_FIRST_ROW: Before terminal output, screen resflesh and focus first row
//  - DEBUG: stdr + stderr
//  - NO: no output (bacground exec)
// * onAutoExec
//   -> ready for start and end script
//  - ON: start or end exec on
//  - OFF: exec off (default)
// * onUpdateLastModify
//   -> how updating file last modified status when executing
//  - ON: update this (default)
//  - OFF: no update this
// * ignoreHistoryPaths
//   -> ignore history path like grep -v
// * historySwitch
//  -> switch app history with url history
//  - ON: switch
//  - OFF: no switch
//  - INHERIT: inherit config setting (default)
// * onHistoryUrlTitle
//   -> how adding url title to history
//  - ON: add
//  - OFF: no
// * srcImageAnchorLongPressMenuFilePath
//   -> src image ancher long press menu list
//      DSL button
//          - drag and sort long press menu list
//      ADD button
//          - Add script to long press menu list
// * srcAnchorLongPressMenuFilePath
//   -> src ancher long press menu list
//      DSL button
//          - drag and sort long press menu list
//      ADD button
//          - Add script to long press menu list
// * imageLongPressMenuFilePath
//   -> image long press menu list
//      DSL button
//          - drag and sort long press menu list
//      ADD button
//          - Add script to long press menu list
// * homeScriptUrlsPath
//  -> specified script, url and html put always bottom in url history
//     ex) homeScriptUrlsPath=$\{file_path}
//      DSL button
//          - drag and sort home url script List
//      ADD button
//          - Add fannel to home url script list
// * homeFannelsPath
//   -> specified fannels put always bottom in app history 
//     ex) homeFannelsPath=$\{file_path}
//      DSL button
//          - drag and sort home fannels list
//      ADD button
//          - Add fannel to home fannel list
// * hideSettingVariables
//   -> specified setting varialle you want to hidden when edit
//     ex) hideSettingVariables="editExecute"
//     ex) hideSettingVariables="historySwitch"
//     ex) hideSettingVariables=..
// * urlHistoryOrButtonExec
//   -> switch url history or button script exec
//  - INHERIT: inherit config setting
//  - URL_HISTORY: switch url history
//  - BUTTON_EXEC: switch url button script exec
// * onAdBlock
//   -> adblock switch
//  - INHERIT: inherit config setting
//  - ON: on
//  - OFF: off
// * onUrlLaunchMacro
//   -> url launch macro(when set, cmdclick web terminal don't output)
//  - OFF: no launch
//  - RECENT: recent use url launch
//  - FREQUENCY: most use url launch
// * onUrlHistoryRegister
//   -> url history update signal
//  - ON: update
//  - OFF: no update
// * disableSettingButton
//   -> setting button diable
//  - ON: on
//  - OFF: off
// * disableEditButton
//   -> edit button diable
//  - ON: on
//  - OFF: off
// * disablePlayButton
//   -> play button diable
//  - ON: on
//  - OFF: off
// * execJsOrHtmlPath
//   -> execute javascript or html file path
//   - disable, when onUrlLaunchMacro is not OFF
// * terminalFontZoom
//   -> adjust terminal font size (percentage)
// * terminalFontColor
//   -> adjust terminal font color
// * terminalColor
//   -> adjust terminal background color
// * execPlayBtnLongPress
//  -> execute when play button long press in editExecute=EditExecute
//    - WEB_SEARCH: apear web search bar
//    - PAGE_SEARCH: apear page search bar
//    - js file path: execute js file
// * execEditBtnLongPress
//  -> execute when edit button long press
//    - WEB_SEARCH: apear web search bar
//    - PAGE_SEARCH: apear page search bar
//    - js file path: execute js file
// * setReplaceVariables
//   -> string replaced with certain string
//  - ex) setReplaceVariables="{replaceVariablle1}={repalce string1}"
//  - ex) setReplaceVariables="{replaceVariablle2}={repalce string2}"
//  - ex) setReplaceVariables="{replaceVariablle3}={repalce string3}"
//  - ex) setReplaceVariables="..."
// * setVariableTypes
//   -> cmdsection gui edit mini program, reference to github for detail (like gtk yad)
//  - ex) spinner: {cmdVariable}:CB=ON!OFF  
//  - ex) num crementer: {cmdVariable}:NUM=1!1..100!1 (({init})!{min}..{max}!{step})
//  - ex) file selector: {cmdVariable}:FL=
//  - ex) button: {cmdVariable}:BTN=
//    - button execute command 
//      ex) echo $0  
//             ("$0" is current shell path
//      ex) ::BackStack:: ls
//             ("::BackStack::" is backstack, only work when prefix
//      ex) ::BackStack:: ls
//             ("::BackStack::" enable terminal output
//      ex) top -n 1 > /dev/null  
//             (when suffix is "> /dev/null" or "> /dev/null 2>&1", no output
//  - ex) dir selector: {cmdVariable}:DIR=
//  - ex) read only: {cmdVariable}:RO=
//  - ex) password: {cmdVariable}:H=
//  - enable multiple specification
//  - ex) 
//  setVariableTypes="{cmdVar1}:CB=ON!OFF"
//  setVariableTypes="{cmdVar2}:FL="
//  setVariableTypes="..."
// * beforeCommand
//   -> before shell script execute, run command
// * afterCommand
//   -> after shell script execute, run command
// * scriptFileName
//   -> your shell file name
// * overrideItemClickExec
//   -> about whether to exc js and shell script item on click
//    - OFF: no exec
//    - ON: exec (default)
//    - passCmdVariableEdit
//   -> ON: pass cmd variable edit
//
/// LABELING_SECTION_END


/// SETTING_SECTION_START
terminalDo="ON"
editExecute="NO"
terminalSizeType="OFF"
terminalOutputMode="NORMAL"
onUpdateLastModify="OFF"
historySwitch="INHERIT"
urlHistoryOrButtonExec="INHERIT"
onAdBlock="INHERIT"
srcImageAnchorLongPressMenuFilePath="${01}/${001}/longPressMenuDir/srcImageAnchorLongPressMenu.txt"
srcAnchorLongPressMenuFilePath="${01}/${001}/longPressMenuDir/srcAnchorLongPressMenu.txt
imageLongPressMenuFilePath="${01}/${001}/longPressMenuDir/imageLongPressMenu.txt
noScrollSaveUrls="${01}/${001}/settings/noScrollSaveUrls.txt"
overrideItemClickExec="ON
onUrlHistoryRegister="ON"
ignoreHistoryPaths=""
execJsOrHtmlPath="${01}/selectMenu.js"
terminalFontZoom=""            
terminalColor=""
terminalFontColor=""
execPlayBtnLongPress=""
execEditBtnLongPress=""
setReplaceVariables=""
setVariableTypes=""
beforeCommand=""
afterCommand=""
scriptFileName="internetButtonExec.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
/// CMD_VARIABLE_SECTION_END


/// Please write bellow with javascript


