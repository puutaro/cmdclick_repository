
jsFileSystem.jsEcho(
	"NORMAL",
	"--"
);

setTimeout(
	jsToast.short("aaaa"), 
	5000
);
const returnValue = jsCmd.exec(
	"cd /storage/emulated/0/Documents/cmdclick/AppDir/default; pwd; adb push gohello /data/local/tmp/"
);
alert(returnValue + "--");

const returnValue2 = jsCmd.adbShell(
	"cd /storage/emulated/0/Documents/cmdclick/AppDir/default; pwd; adb push gohello /data/local/tmp/"
);
alert(returnValue2 + "--");


const returnValue3 = jsCmd.rExec(
	"sh\t-c\tls\t/storage/emulated/0/Documents/cmdclick/AppDir/default"
);
alert(returnValue3 + "--");