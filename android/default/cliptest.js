

/// LABELING_SECTION_START
// clipboad formatter @maker
// ## Cmd Variables
// --------

// ### upUrlOrCp_cdfdg
// Launch url
//
// ## Setting Variables
// --------
// ### onUrlHistoryRegister
// Url history update signal
//
// | switch type | description |
// | ------- | ------- |
// | `ON` | update |
// | `OFF` | no update |
//
/// LABELING_SECTION_END


/// SETTING_SECTION_START
editExecute="ALWAYS"
terminalOutputMode="NORMAL"
terminalSizeType="LONG"
onUrlHistoryRegister="OFF"
onAdBlock="OFF"
hideSettingVariables="editExecute"
hideSettingVariables="terminalOutputMode"
hideSettingVariables="terminalSizeType"
hideSettingVariables="onAdBlock"
hideSettingVariables="setVariableTypes"
setVariableTypes="newline:RO="
setVariableTypes="tldly:TXT:ELSB=listPath=/storage/emulated/0/Documents/cmdclick/AppDir/default/cliptestDir/list/tldlyList!limitNum=20"
setVariableTypes="newline:RO="
setVariableTypes="upUrlOrCp_cdfdg:TXT:ELSB:BTN=listPath=/storage/emulated/0/Documents/cmdclick/AppDir/default/cliptestDir/list/upUrlOrCp_cdfdgList!limitNum=20|cmd=jsf '${0}' upUrlOrCp_cdfdg"
scriptFileName="clipFormatter.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
mmekr=""
// cmdclickNewline
newline="|n"
tldly=""
// cmdclickNewline
newline="|n"
upUrlOrCp_cdfdg=""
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

	if(mmekr){
		clipBody += newlines + mmekr + "\n";
	} else {
		newlines = "";
	};

	newlines += "\n";
	if(tldly){
		clipBody += newlines + tldly + "\n";
	} else {
		newlines = "";
	};

	newlines += "\n";
	jsListSelect.updateListFileCon(
		`/storage/emulated/0/Documents/cmdclick/AppDir/default/cliptestDir/list/tldlyList`,
		tldly
	);
	jsUtil.copyToClipboard(clipBody, 10);
	jsToast.short(clipBody);
};

function urlLaunchOrClip(LAUNCH_URL){
	if(
		LAUNCH_URL.startsWith("https://")
		|| LAUNCH_URL.startsWith("http://")
		|| LAUNCH_URL.startsWith("/")
		|| LAUNCH_URL.startsWith("file://")
	){
		jsUrl.loadUrl(LAUNCH_URL);
		return;
	};
	jsUtil.copyToClipboard(LAUNCH_URL, 10);
	jsToast.short("text to clipboard");
};


switch(firstArgs){
	case clipMode:
		execClipMode();
		break;
	case "upUrlOrCp_cdfdg":
		jsListSelect.updateListFileCon(
		`/storage/emulated/0/Documents/cmdclick/AppDir/default/cliptestDir/list/upUrlOrCp_cdfdgList`,
			upUrlOrCp_cdfdg
		);
		urlLaunchOrClip(upUrlOrCp_cdfdg);
		break;
};
