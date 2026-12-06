

/// LABELING_SECTION_START
// update
/// LABELING_SECTION_END


/// SETTING_SECTION_START
terminalDo="ON"
editExecute="ALWAYS"
terminalOutputMode="NORMAL"
setVariableTypes="To_Name:ECB=麻野様!高羽様!原園様"
setVariableTypes="FIRST_GREETING:ECB=ご紹介ありがとうございます。!ご連絡ありがとうございます。!お世話になります!ご連絡が遅くなり、失礼致しました。!夜分遅く、ご連絡ありがとうございます。!夜分遅く、ご紹介ありがとうございます。"
setVariableTypes="MAIL_BODY:ECB=ご質問にお答え致します。!下記のお時間にてお願いしたく存じます。"
setVariableTypes="FINISH_GREETING:ECB=引き続き、宜しくお願い致します。!宜しくご査収の程、お願い致します。ご査収のほど、宜しくお願い致します。!以上、宜しくお願い致します。!宜しくご査収下さいませ。!当日はどうぞ、宜しくお願い致します。"
setVariableTypes="LAUNCH_GMAIL:BTN=jsf '${0}' url"
scriptFileName="clipFormatter.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
To_Name="浅沼様"
FIRST_GREETING="ご連絡ありがとうございます。"
MAIL_BODY=""
BONUS_COMMENHT=""
FINISH_GREETING="引き続き、宜しくお願い致します。"
LAUNCH_GMAIL="https://mail.google.com/mail/mu/mp/683/#tl/%E5%8F%97%E4%BF%A1%E3%83%88%E3%83%AC%E3%82%A4"
/// CMD_VARIABLE_SECTION_END



/// Please write bellow with shell script




let args = jsArgs.get().split("\t");
const firstArgs = args.at(0);


let currentFilePathList = "${0}".replace(/^file:\/\//, '').split('/');
const parentDirPath = currentFilePathList.slice(0, currentFilePathList.length - 1).join('/');

const clipMode = "";
const urlLaunchMode = "url";

function execClipMode(){
	const mailGreeting = To_Name + "\n" + FIRST_GREETING + "\n" + "北村です。\n\n";
	var closing = "";
	if(BONUS_COMMENHT){
		closing = FINISH_GREETING + "\n\n"  + "※ " + BONUS_COMMENHT + "\n\n\n" + "北村\n";
	} else {
		closing = FINISH_GREETING + "\n\n\n" + "北村\n";
	};
	var mailContents = "";
	if(MAIL_BODY){
		mailContents = mailGreeting + MAIL_BODY + "\n\n\n" + closing; 
	} else {
		mailContents = mailGreeting + "\n\n\n\n" + closing;
	};

	jsUtil.copyToClipboard(mailContents, 10);
	jsToast.short("copy to clipboard");
	jsIntent.launchAppView();
};

function gmailLaunchMode(){
	window.location.href = LAUNCH_GMAIL;
};


switch(firstArgs){
	case clipMode:
		execClipMode();
		exit();
		break;
	case urlLaunchMode:
		gmailLaunchMode();
		exit();
		break;
};
