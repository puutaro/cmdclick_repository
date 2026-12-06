

/// LABELING_SECTION_START
// update
/// LABELING_SECTION_END


/// SETTING_SECTION_START
terminalDo="ON"
editExecute="ALWAYS"
terminalSizeType="SHORT"
historySwitch="ON"
terminalOutputMode="NORMAL"
setVariableTypes="targetDirPath:DIR="
scriptFileName="showFileList.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
targetDirPath="/storage/emulated/0/Documents/cmdclick/AppDir/default"
htmlFileName="dirList"
/// CMD_VARIABLE_SECTION_END



/// Please write bellow with shell script

function exit(){
	throw new Error('終了します');
};

let args = jsArgs.get().split("\t");
const firstArgs = args.at(0);

const promptMessage = "click from above file";
const itemClickJs = `alert("your click " + itemName)`;
const itemLongClickJs = `alert("your long click " + itemName)`;
const realTimeListSetJs = `return ['illamon','fragment','latterly','dysgenics','zupus']`;

// jsFileSystem.showFileList(
// 	scriptFileName,
// 	terminalOutputMode,
// );

jsIntent.launchFzSite(
        htmlFileName,
        promptMessage,
        itemClickJs,
        itemLongClickJs,
        realTimeListSetJs
    );