

/// LABELING_SECTION_START
// Table of Contents
// -------
// * [Setting variables](#setting-variables)
//  * [scriptFileName](#scriptfilename)
//  * [terminalSizeType](#terminalsizetype)
//  * [terminalOutputMode](#terminaloutputmode)
//  * [onAutoExec](#onautoexec)
//  * [onUpdateLastModify](#onupdatelastmodify)
//  * [ignoreHistoryPaths](#ignorehistorypaths)
//  * [historySwitch](#historyswitch)
//  * [onHistoryUrlTitle](#onhistoryurltitle)
//  * [srcImageAnchorLongPressMenuFilePath](#srcimageanchorlongpressmenufilepath)
//  * [srcAnchorLongPressMenuFilePath](#srcanchorlongpressmenufilepath)
//  * [imageLongPressMenuFilePath](#imagelongpressmenufilepath)
//  * [homeScriptUrlsPath](#homescripturlspath)
//  * [homeFannelsPath](#homefannelspath)
//  * [urlHistoryOrButtonExec](#urlhistoryorbuttonexec)
//  * [onAdBlock](#onadblock)
//  * [onUrlLaunchMacro](#onurllaunchmacro)
//  * [onUrlHistoryRegister](#onurlhistoryregister)
//  * [execJsOrHtmlPath](#execjsorhtmlpath)
//  * [terminalFontZoom](#terminalfontzoom)
//  * [terminalFontColor](#terminalfontcolor)
//  * [terminalColor](#terminalcolor)
//  * [execPlayBtnLongPress](#execplaybtnlongpress)
//  * [execEditBtnLongPress](#execeditbtnlongpress)


// ## Setting variables
// -------
// 
// ### scriptFileName
// Rename script name

// ### terminalSizeType
// `cmdclick terminal` size option

// | option | descripton |
// | ------- | ------- |
// | `OFF` | no adjust (default) |
// | `LONG` | LongSize |
// | `SHORT` | ShortSize |

// ### terminalOutputMode
// Decide output mode in cmdclick terminal (basically, only shellScript)

// | output mode | description |
// | ------- | ------- |
// | `NORMAL` | normal terminal output (default) |
// | `REFLASH` | Before terminal output, screen resflesh |
// | `REFLASH_AND_FIRST_ROW` | Before terminal output, screen resflesh and focus first row |
// | `DEBUG` | stdr + stderr |
// | `NO` | no output (bacground exec) |

// ### onAutoExec
// Ready for start and end script

// | switch | description |
// | ------- | ------- |
// | `ON` | start or end exec on |
// | `OFF` | exec off (default) |

// ### onUpdateLastModify
// How updating file last modified status when executing

// | switch | description |
// | ------- | ------- |
// | `ON` | update this (default) |
// | `OFF` | no update this |

// ### ignoreHistoryPaths
// Ignore history path like grep -v

// ### historySwitch
// Switch app history with url history

// | switch | description |
// | ------- | ------- |
// | `ON` | switch |
// | `OFF` | no switch |
// | `INHERIT` | inherit config setting (default) |

// ### onHistoryUrlTitle
// How adding url title to history

// | switch | description |
// | ------- | ------- |
// | `ON` | add |
// | `OFF` | no |

// ### srcImageAnchorLongPressMenuFilePath
// Src image ancher long press menu list

// | Button type | usage | 
// | --------- | --------- |
// | DSL button | Drag and sort long press menu list |
// | ADD button | Add script to long press menu list |

// ### srcAnchorLongPressMenuFilePath
// Src ancher long press menu list

// | Button type | usage | 
// | ------- | ------- |
// | DSL button | Drag and sort long press menu list |
// | ADD button | Add script to long press menu list |

// ### imageLongPressMenuFilePath
// Image long press menu list

// | Button type | usage | 
// | ------- | ------- |
// | DSL button | Drag and sort long press menu list |
// | ADD button | Add script to long press menu list |

// ### homeScriptUrlsPath
// Specified script, url and html put always bottom in url history
// ex) homeScriptUrlsPath=$\{file_path}

// | Button type | usage | 
// | ------- | ------- |
// | DSL button | Drag and sort home url script List |
// | ADD button | Add fannel to home url script list |

// ### homeFannelsPath
// Specified fannels put always bottom in app history 
// ex) homeFannelsPath=$\{file_path}

// | Button type | usage | 
// | ------- | ------- |
// | DSL button | Drag and sort home fannels list |
// | ADD button | Add fannel to home fannel list |

// ### urlHistoryOrButtonExec
// Switch url history or button script exec

// | switch | description | 
// | ------- | ------- |
// | `INHERIT` | inherit config setting |
// | `URL_HISTORY` | switch url history |
// | `BUTTON_EXEC` | switch url button script exec |

// ### onAdBlock
// Adblock switch

// | switch | description | 
// | ------- | ------- |
// | `INHERIT` | inherit config setting |
// | `ON` | on |
// | `OFF` | off |

// ### onUrlLaunchMacro
// Url launch macro(when set, cmdclick web terminal don't output)

// | switch | description | 
// | ------- | ------- |
// | `OFF` | no launch |
// | `RECENT` | recent use url launch |
// | `FREQUENCY` | most use url launch |

// ### onUrlHistoryRegister
// Url history update signal

// | switch | description | 
// | ------- | ------- |
// | `ON` | update |
// | `OFF` | no update |

// ### execJsOrHtmlPath
// Execute javascript or html file path
// - disable, when onUrlLaunchMacro is not OFF

// ### terminalFontZoom
// Adjust terminal font size (percentage)

// ### terminalFontColor
// Adjust terminal font color

// ### terminalColor
// Adjust terminal background color

// ### execPlayBtnLongPress
// Execute when play button long press in editExecute=EditExecute

// | type or name | description |
// | ------- | ------- |
// | `WEB_SEARCH` | apear web search bar |
// | `PAGE_SEARCH` | apear page search bar |
// | js file path | execute js file |

// ### execEditBtnLongPress
// Execute when edit button long press

// | type or name | description |
// | ------- | ------- |
// | `WEB_SEARCH` | apear web search bar |
// | `PAGE_SEARCH` | apear page search bar |
// | js file path | execute js file |

//
//
//
// Access bellow url about more detail
// https://github.com/puutaro/CommandClick/blob/master/DEVELOPER.md
//
//
//
/// LABELING_SECTION_END


/// SETTING_SECTION_START
terminalSizeType="OFF"
terminalOutputMode="NORMAL"
onAutoExec="ON"
onUpdateLastModify="OFF"
onHistoryUrlTitle="OFF"
historySwitch="INHERIT"
urlHistoryOrButtonExec="INHERIT"
onAdBlock="INHERIT"
onUrlLaunchMacro="RECENT"
srcImageAnchorLongPressMenuFilePath="/storage/emulated/0/Documents/cmdclick/AppDir/default/cmdclickStartupDir/longPressMenuDir/srcImageAnchorLongPressMenu.txt"
srcAnchorLongPressMenuFilePath="/storage/emulated/0/Documents/cmdclick/AppDir/default/cmdclickStartupDir/longPressMenuDir/srcAnchorLongPressMenu.txt"
imageLongPressMenuFilePath="${01}/${001}/longPressMenuDir/imageLongPressMenu.txt"
ignoreHistoryPaths=""
execJsOrHtmlPath=""
homeScriptUrlsPath="${01}/${001}/settings/homeScriptUrlsPath.txt"
noScrollSaveUrls="${01}/${001}/settings/noScrollSaveUrls.txt"
terminalFontZoom=""
terminalFontColor=""
terminalColor=""
hideSettingVariables="scriptFileName"
hideSettingVariables="onUpdateLastModify"
scriptFileName="cmdclickStartup.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
/// CMD_VARIABLE_SECTION_END


/// Please write bellow with javascript

