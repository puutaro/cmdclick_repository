

/// LABELING_SECTION_START
// update
/// LABELING_SECTION_END


/// SETTING_SECTION_START
terminalDo="ON"
editExecute="ALWAYS"
terminalSizeType="SHORT"
historySwitch="ON"
terminalOutputMode="NORMAL"
setReplaceVariable="TEST_REPLACE_VALUE=test_replace_value"
setReplaceVariable="TEST_REPLACE_VALUE2=${TEST_REPLACE_VALUE}/test_replace_value2"
setReplaceVariable="APP_DIR_PATH=${01}/updateShellFileNameDir"
setReplaceVariable="TEXT_LIST_FILE_PATH=${APP_DIR_PATH}/testList"
setVariableTypes="word:CB=on!off,word2:MDIR="
setVariableTypes="word:CB=3!2"
setVariableTypes="word3:CB=a!2!${TEST_REPLACE_VALUE2}!${TEST_REPLACE_VALUE}"
setVariableTypes="wordnum:NUM=0..1000!1"
setVariableTypes="wordnumb:NUMB=0..1000!1|bash '${0}'"
setVariableTypes="word5:RO="
setVariableTypes="word6:BTN="
setVariableTypes="word7:H="
setVariableTypes="word8:DT="
setVariableTypes="word9:CLR="
setVariableTypes="word10:BTN="
setVariableTypes="word20cbb:CBB=1!2222222222222!33333333333333|bash '${0}'"
setVariableTypes="word20ecb:ECB=adag!123!456"
setVariableTypes="word22ecbb:ECBB=1!123!456|bash '${0}'"
setVariableTypes="word20efcb:EFCB=${01}&tube&NoExtend"
setVariableTypes="word20efcbb:EFCBB='${01}|tube'&NoExtend|::TermOut:: jsf '${0}' form 'aa bb"
setVariableTypes="word23flb:FLB=bash '${0}'"
setVariableTypes="word24dirb:DIRB=bash '${0}'"
setVariableTypes="wordEB:EB=bash '${0}'"
setVariableTypes="wordCLRB:CLRB=bash '${0}'"
setVariableTypes="wordFormCLRB:BTN=::TermOut:: jsf '${0}' form 'aa bb' 	cc 33  'dd ああ'"
setVariableTypes="wordListCLRB:BTN=::TermOut:: jsf '${0}' list 'aa bb' 	cc 33  'dd ああ'"
setVariableTypes="wordESiteCLRB:BTN=::NoJsTermOut:: jsf '${0}' esite 'aa bb' 	cc 33  'dd ああ'"
setVariableTypes="wordTime:TM="
setVariableTypes="wordEmcb:EMCB=aa!bb!cc!dd"
setVariableTypes="wordEmcbb:EMCBB=aa!bb!cc!dd|jsf '${0}' "
beforeCommand="echo before"
afterCommand="echo after"
scriptFileName="updateShellFileName.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
word="on"
//dumm2
word2="hello"
word="3"
//dummy
word3="2"
wordnum="8"
wordnumb="0"
word4='　"ad '
word5="1234"
word6="BackStack am broadcast -a 'com.puutaro.commandclick.url.launch' --es url 'https://megamich.com/jk/48640_2.html' > /dev/null"
word7="123"
word8="2023-1-15"
word9="#FF776FFF"
word10="echo '${0}'"
word20cbb="1"
word20ecb="赤坂"
word22ecbb="1"
word20efcb="tubeCrara"
word23flb=""
word24dirb=""
wordEB="wordeb"
wordListCLRB="wordCLRBlist"
wordFormCLRB="wordCLRBform"
wordESiteCLRB="wordCLRBesite"
word20efcbb="tubeCrara"
wordBtn="222"
wordTime="12:30"
wordEmcb=
wordEmcbb=
/// CMD_VARIABLE_SECTION_END



/// Please write bellow with shell script

function exit(){
	throw new Error('終了します');
}

let args = jsArgs.get().split("\t");
const firstArgs = args.at(0);


// ccimport "${01}/import_test2.js"
ccimport "https://raw.githubusercontent.com/puutaro/hello-world/master/import_test2.js";

// ccimport "/android_asset/js/import_test2.js";

ccimport "https://ajax.googleapis.com/ajax/libs/jquery/3.2.1/jquery.min.js";
alert(jQuery('body').text());
hello();


jsFileSystem.fileEcho(
	scriptFileName,
	terminalOutputMode,
);

jsFileSystem.jsEcho(
	terminalOutputMode,
	args.join("||")
);

jsToast.short("${TEST_REPLACE_VALUE2}");
let currentFilePathList = "${0}".replace(/^file:\/\//, '').split('/');
const parentDirPath = currentFilePathList.slice(0, currentFilePathList.length - 1).join('/');
const editFilePath = parentDirPath + '/' + "tubePlayList";
const srcFilePath = parentDirPath + '/system/url/' + "cmdclickUrlHistory";

function listDialogShow(){
	const selectedElement = jsDialog.listDialog(
		"Select bellow list",
		"",
		"3a9e589\tahteuu\t56hj\taaa\tbbb\tcc\teee\trrr\tyyy\tuuuu\tiiii\teeee\twwwww\thhhhh\tkkklkk\tyukduy\tdfhjtydjy\tsdfhdryj\thrjyt\tehsuij\tytrejyr");
	jsFileSystem.jsEcho(
		terminalOutputMode,
		selectedElement
	);
};


function formDialogShow(){
	const formContents = jsDialog.formDialog(
		"Edit bellow form",
		"lcb:LCB=${TEXT_LIST_FILE_PATH}\tefcb:EFCB=|tube\tnumber:NUM=2!1..100!1\tpassword:H=\ttxt:TXT=\tcb:CB=aa!bb!あああああああああああああああああああああああああああああああああああああああああああああああああああああああああああああああああああ\tcb2:CB=gg!tt\tcb3:ECB=gg!tt",
		`lcb=aaaa\tefcb=tubeCrara\tnumber=\tpassword=\ttxt=cb2=tt\tdb3=gg`,
	);

	jsFileSystem.jsEcho(
		terminalOutputMode,
		formContents
	);
};

switch(firstArgs){
	case "form":
		formDialogShow();
		exit();
		break;
	case "list":
		listDialogShow();
		exit();
		break;
	case "esite":
		jsIntent.launchEditSite(
			editFilePath,
			srcFilePath,
			"false",
			"urlString.startsWith('http') && urlString.includes(\"youtube\");"
		);
		exit();
		break
};

// location.href = "https://github.com/puutaro/CommandClick/releases/tag/v0.0.11";
alert("file exec");

alert("aa");
const dispJpeg = "/storage/emulated/0/Pictures/1609850738145.jpg";
const difPdf = "/storage/emulated/0/Documents/cmdclick/AppDir/default/txtPdfViewerDir/1.入社誓約書.pdf";
const dispTxt = "/storage/emulated/0/Documents/cmdclick/AppDir/default/txtPdfViewerDir/3.身元保証書.txt";
const imageName = jsDialog.gridDialog(
        "title",
        "",
        `${dispJpeg}\t${dispJpeg}\t${difPdf}\t${dispTxt}`
    );
alert(imageName + "aa");
exitZero();