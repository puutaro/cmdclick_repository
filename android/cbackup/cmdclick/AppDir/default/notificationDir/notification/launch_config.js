
intentType=notification,
notificationType=launch,
notificationStyle=type=normal!compactActionsInts=0,
channelNum=CHANEL_NUMBER,
iconName=copy,
importance=high,
title=test,
message=test msg,
onDelete=
	shellPath=DELETE_SHELL_PATH,
button=
	label=TOAST
		!shellPath=TOAST_SHELL_PATH
	|label=CANCEL
		!shellPath=DELETE_SHELL_PATH
		!args=CHANEL_NUMBER
