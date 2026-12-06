
const scrollingElement = (document.scrollingElement || document.body);
if(true){
    scrollingElement.scrollTop = document.body.offsetHeight;
};
var toFilterSource2 = document.getElementById('message');
alert("aaa");
const percent = String.fromCharCode('％'.charCodeAt(0) - 0xFEE0);
let exp = /[^href=\"](\b(https?|ftp|file):\/\/[-A-Z0-9+&@#\/&#37;?=~_|!:,.;]*[-A-Z0-9+&@#\/&#37;=~_|])/ig;
$('#onCmdClickFilter')
    .html(
        $('#onCmdClickFilter')
        .html().replaceAll(percent, "CMDCLICK_PERCENT_CHAR")
        .replace(exp,"<a href='$1' target='_blank'>$1</a>")
        .replaceAll("CMDCLICK_PERCENT_CHAR", percent)
        .replace(/cmdclickLeastTagspan/g, "<a")
        .replace(/cmdclickLeastTag\/span/g, "</a")
        .replace(/cmdclickLeastTag/g, "<")
        .replace(/cmdclickGreatTag/g, ">")
    );
