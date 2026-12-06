

/// LABELING_SECTION_START
// clipboad formatter @maker
// qqixd: text input with label
// vncmu: text input with label
// launchUrl_kmspp: Launch url
// launchUrl_jbdsp: Launch url
// --
// --
// bellow setting variable main line up
// * terminalOutputMode decide output mode in cmdclick terminal
//  - NORMAL: normal terminal output (default)
//  - REFLASH: Before terminal output, screen resflesh
//  - REFLASH_AND_FIRST_ROW: Before terminal output, screen resflesh and focus first row
//  - DEBUG: stdr + stderr
//  - NO: no output (bacground exec)
/// LABELING_SECTION_END


/// SETTING_SECTION_START
editExecute="ALWAYS"
terminalOutputMode="NORMAL"
setVariableTypes="launchUrl_kmspp:EB=jsf '${0}' launchUrl_kmspp"
setVariableTypes="launchUrl_jbdsp:EB=jsf '${0}' launchUrl_jbdsp"
scriptFileName="clipText.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
qqixd="相変わらす、"
vncmu="さえずり"
launchUrl_kmspp="勝手に"
launchUrl_jbdsp="何か"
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

	if(qqixd){
		clipBody += newlines + "qqixd: " + qqixd + "\n";
	} else {
		newlines = "";
	};

	if(vncmu){
		clipBody += newlines + "vncmu: " + vncmu + "\n";
	} else {
		newlines = "";
	};

	jsUtil.copyToClipboard(clipBody, 10);
	jsToast.short("copy to clipboard");
};

function UrlLauncher(LAUNCH_URL){
	window.location.href = LAUNCH_URL;
};


switch(firstArgs){
	case clipMode:
		execClipMode();
		break;
	case "launchUrl_kmspp":
		UrlLauncher(launchUrl_kmspp);
		break;
	case "launchUrl_jbdsp":
		UrlLauncher(launchUrl_jbdsp);
		break;
};