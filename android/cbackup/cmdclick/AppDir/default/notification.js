

/// SETTING_SECTION_START
editExecute="ALWAYS"
setVariableTypes="toast:BTN:HL=cmd=jsf '${0}' toast!label=this"
setVariableTypes="notification:BTN:HL=cmd=jsf '${0}' notification!label=this"
setVariableTypes="launch_url:BTN:HL=cmd=jsf '${0}' launch_url!label=this"
setVariableTypes="killThis:BTN:HL=cmd=jsf '${0}' killThis!label=this"
setVariableTypes="execBack:BTN:HL=cmd=jsf '${0}' execBack!label=this"
setVariableTypes="sshCmd:BTN:HL=cmd=jsf '${0}' sshCmd!label=this"
scriptFileName="notification.js"
/// SETTING_SECTION_END


/// CMD_VARIABLE_SECTION_START
toast=""
notification=""
launch_url=""
killThis=""
execBack=""
sshCmd=""
/// CMD_VARIABLE_SECTION_END



let args = jsArgs.get().split("\t");
const FIRST_ARG = args.at(0);

switch(FIRST_ARG){
	case "toast":
		jsUbuntu.execScript(
			"${01}/${001}/shell/toast.sh",
			"arg1\targ2",
		);
		break;
	case "notification":
		jsUbuntu.execScript(
			"${01}/${001}/shell/launch.sh",
			"arg1\targ2",
		);
		break;
	case "launch_url":
		jsToast.short("url");
		jsUbuntu.execScript(
			"${01}/${001}/shell/launch_url.sh",
			"arg1\targ2",
		);
		break;
	case "killThis":
		jsToast.short("killThis");
		jsUbuntu.execScript(
			"${01}/${001}/shell/killThis.sh",
			"",
		);
		break;
	case "execBack":
		jsToast.short("execBack");
		jsUbuntu.runByBackground(
			"${01}/${001}/shell/execBack.sh",
			"arg1\targ2",
			1
		);
		break;
	case "sshCmd":
		jsToast.short("sshCmd");
		const output = jsUbuntu.execScript(
			"${01}/${001}/shell/echo.sh",
			`aa aa\tbb`,
		);
		alert(output + "--");
		break;
};