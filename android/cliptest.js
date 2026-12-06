

/// LABELING_SECTION_START
// clipboad formatter @maker
// ypsbo: text input with label
// launchUrl_cuuyx: Launch url
// --
// --
// bellow setting variable main line up
// * EditExecute is edit mode change
//	- NO is normal edit
//	- ONCE is one time edit and execute
//	- ALWAYS is always edit and execute
// * terminalOutputMode decide output mode in cmdclick terminal
//  - NORMAL: normal terminal output (default)
//  - REFLASH: Before terminal output, screen resflesh
//  - REFLASH_AND_FIRST_ROW: Before terminal output, screen resflesh and focus first row
//  - DEBUG: stdr + stderr
//  - NO: no output (bacground exec)
// * terminalSizeType is cmdclick terminal size option
//  - OFF: no adjust (default)
//  - LONG: LongSize
//  - SHORT: ShortSize
/// LABELING_SECTION_END


/// SETTING_SECTION_START
editExecute="ALWAYS"
terminalOutputMode="NORMAL"
terminalSizeType="LONG"
setVariableTypes="yucpr2:ELCB=/storage/emulated/0/Documents/cmdclick/AppDir/default/cliptestDir/list/yucpr2List!20"
setVariableTypes="newline:RO="
setVariableTypes="launchUrl_cuuyx:ELCBB=/storage/emulated/0/Documents/cmdclick/AppDir/default/cliptestDir/list/launchUrl_cuuyxList!20|jsf '${0}' launchUrl_cuuyx"
scriptFileName="clipFormatter.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
eecnm="赤さ"
yucpr2=""
// cmdclickNewline
// cmdclickNewline
newline="|n|n"
ypsbo="キータッチ"
launchUrl_cuuyx=""
/// CMD_VARIABLE_SECTION_END


/// Please write bellow with shell script



let args = jsArgs.get().split("\t");
const firstArgs = args.at(0);

let currentFilePathList = "${0}".replace(/^file:\/\//, '').split('/');
const parentDirPath = currentFilePathList.slice(0, currentFilePathList.length - 1).join('/');

const clipMode = "";
const urlLaunchMode = "url";


function execClipMode(){
	var clipBody = "";
	var newlines = "";

	if(eecnm){
		clipBody += newlines + eecnm + "\n";
	} else {
		newlines = "";
	};

	if(yucpr2){
		clipBody += newlines + yucpr2 + "\n";
	} else {
		newlines = "";
	};

	newlines += "\n";
	newlines += "\n";
	if(ypsbo){
		clipBody += newlines + "ypsbo: " + ypsbo + "\n";
	} else {
		newlines = "";
	};

	jsListSelect.updateListFileCon(
		`/storage/emulated/0/Documents/cmdclick/AppDir/default/cliptestDir/list/yucpr2List`,
		yucpr2
	);
	jsUtil.copyToClipboard(clipBody, 10);
	jsFileSystem.fileEcho(
		scriptFileName,
		terminalOutputMode,
	);
	jsFileSystem.jsEcho(
		terminalOutputMode,
		clipBody,
	);
	jsToast.short("copy to clipboard");
};

function UrlLauncher(LAUNCH_URL){
	window.location.href = LAUNCH_URL;
};


switch(firstArgs){
	case clipMode:
		execClipMode();
		break;
	case "launchUrl_cuuyx":
		jsListSelect.updateListFileCon(
		`/storage/emulated/0/Documents/cmdclick/AppDir/default/cliptestDir/list/launchUrl_cuuyxList`,
			launchUrl_cuuyx
		);
		UrlLauncher(launchUrl_cuuyx);
		break;
};
