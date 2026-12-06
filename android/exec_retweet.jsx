
function clickConfirmRetweet() { 
	document.querySelector('[data-testid="retweetConfirm"]').click();
	if(history.length>1) history.back();
};


function sleep(waitMsec) {
  var startMsec = new Date();
 
  // 指定ミリ秒間だけループさせる（CPUは常にビジー状態）
  while (new Date() - startMsec < waitMsec);
};


function clickReteet() {
	var roopTimes = 0;
	while(true){
		arialabel = document.querySelector('[aria-label="リツイート"]');
		if(arialabel) break;
		sleep(500);
		roopTimes++;
		if(roopTimes > 20) {
			alert('timeover, retry');
			throw new Error('exit');
		};
	};
	arialabel.click();
	window.setTimeout( clickConfirmRetweet, 100 );
	// alert(document.documentElement.outerHTML); 
};


window.setTimeout( clickReteet, 10000 );