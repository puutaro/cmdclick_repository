

/// LABELING_SECTION_START
// GPT3.5 free client @puutaro
// * TXT_TO_CLIP -> copy text to clipboard and launch gpt35 site
// bellow setting variable main line up
// * EditExecute is edit mode change
//	- NO is normal edit
//	- ONCE is one time edit and execute
//	- ALWAYD is always edit and execute
// * terminalSizeType is cmdclick terminal size option
//  - OFF: no adjust (default)
//  - LONG: LongSize
//  - SHORT: ShortSize
// * terminalFontZoom adjust terminal font size (percentage)
/// LABELING_SECTION_END


/// SETTING_SECTION_START
editExecute="ALWAYS"
terminalSizeType="LONG"
onUrlHistoryRegister="OFF"
terminalFontZoom="130"
setVariableTypes="LAUNCH_GPT35:RO="
setVariableTypes="TXT_TO_CLIP1:EB=::TermLong::jsf '${0}' TXT_TO_CLIP1"
setVariableTypes="TXT_TO_CLIP2:EB=::TermLong::jsf '${0}' TXT_TO_CLIP2"
setVariableTypes="TXT_TO_CLIP3:EB=::TermLong::jsf '${0}' TXT_TO_CLIP3"
setVariableTypes="TXT_TO_CLIP4:EB=::TermLong::jsf '${0}' TXT_TO_CLIP4"
setVariableTypes="TXT_TO_CLIP5:EB=::TermLong::jsf '${0}' TXT_TO_CLIP5"
setVariableTypes="TXT_TO_CLIP6:EB=::TermLong::jsf '${0}' TXT_TO_CLIP6"
setVariableTypes="TXT_TO_CLIP7:EB=::TermLong::jsf '${0}' TXT_TO_CLIP7"
setVariableTypes="TXT_TO_CLIP8:EB=::TermLong::jsf '${0}' TXT_TO_CLIP8"
setVariableTypes="TXT_TO_CLIP9:EB=::TermLong::jsf '${0}' TXT_TO_CLIP9"
setVariableTypes="TXT_TO_CLIP10:EB=::TermLong::jsf '${0}' TXT_TO_CLIP10"
setVariableTypes="TXT_TO_CLIP11:EB=::TermLong::jsf '${0}' TXT_TO_CLIP11"
setVariableTypes="TXT_TO_CLIP12:EB=::TermLong::jsf '${0}' TXT_TO_CLIP12"
setVariableTypes="TXT_TO_CLIP13:EB=::TermLong::jsf '${0}' TXT_TO_CLIP13"
setVariableTypes="TXT_TO_CLIP14:EB=::TermLong::jsf '${0}' TXT_TO_CLIP14"
setVariableTypes="TXT_TO_CLIP15:EB=::TermLong::jsf '${0}' TXT_TO_CLIP15"
setVariableTypes="TXT_TO_CLIP16:EB=::TermLong::jsf '${0}' TXT_TO_CLIP16"
setVariableTypes="TXT_TO_CLIP17:EB=::TermLong::jsf '${0}' TXT_TO_CLIP17"
setVariableTypes="TXT_TO_CLIP18:EB=::TermLong::jsf '${0}' TXT_TO_CLIP18"
setVariableTypes="TXT_TO_CLIP19:EB=::TermLong::jsf '${0}' TXT_TO_CLIP19"
setVariableTypes="TXT_TO_CLIP20:EB=::TermLong::jsf '${0}' TXT_TO_CLIP20"
scriptFileName="cmdGpt35.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
LAUNCH_GPT35="https://huggingface.co/spaces/kunishou/Rapid-GPT"
TXT_TO_CLIP1="今日、注目のIT業界のnewsを箇条書きで10個教えて"
TXT_TO_CLIP2="今日、pythonに関する注目のnewsを箇条書きで7個教えて"
TXT_TO_CLIP3="今日、awsに関する注目のnewsを箇条書きで7個教えて"
TXT_TO_CLIP4="今日、javascriptに関する注目のnewsを箇条書きで7個教えて"
TXT_TO_CLIP5="今日、rustに関する注目のnewsを箇条書きで7個教えて"
TXT_TO_CLIP6="今日、androidに関する注目のnewsを箇条書きで7個教えて"
TXT_TO_CLIP7="今日、webAssemblyに関する注目のnewsを箇条書きで7個教えて"
TXT_TO_CLIP8=""
TXT_TO_CLIP9=""
TXT_TO_CLIP10=""
TXT_TO_CLIP11=""
TXT_TO_CLIP12=""
TXT_TO_CLIP13=""
TXT_TO_CLIP14=""
TXT_TO_CLIP15=""
TXT_TO_CLIP16=""
TXT_TO_CLIP17=""
TXT_TO_CLIP18=""
TXT_TO_CLIP19=""
TXT_TO_CLIP20=""
/// CMD_VARIABLE_SECTION_END



/// Please write bellow with shell script


let args = jsArgs.get().split("\t");
const firstArgs = args.at(0);
const launchGpt35Arg = "";
const pasteArg = "paste";


switch(true){
	case firstArgs == "":
		execLaunchGpt35();
		break;
	case firstArgs.includes("TXT_TO_CLIP"):
		pasteText(eval(firstArgs));
		break;
};


function execLaunchGpt35(){
	jsUrl.loadUrl(LAUNCH_GPT35);
};

function pasteText(text){
	jsUtil.copyToClipboard(text, 10);
	jsToast.short("copy ok");
	execLaunchGpt35();
};