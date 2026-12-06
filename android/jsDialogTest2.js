var link = document.createElement("link");
link.rel = "stylesheet";
link.type = "text/css";
link.onload = () => resolve();
link.href = 'https://code.jquery.com/ui/1.12.1/themes/base/jquery-ui.css';
document.getElementsByTagName("head")[0].appendChild(link);


function showDialog(title, message) 
{
    var html_dialog = "<div>" + message + "</div>";
    $(html_dialog).dialog({
        title:   title,
        buttons: {"OK": function() {$(this).dialog("close");}},
        modal: true,
    });
};


function resolve(e){
  var startingTime = new Date().getTime();
  var script1 = document.createElement("SCRIPT");
    script1.src = 'https://code.jquery.com/jquery-1.12.4.js';
    script1.type = 'text/javascript';

    document.getElementsByTagName("head")[0].appendChild(script1);
    var checkReady = function(callback) {
        if (window.jQuery) {
            callback(jQuery);
        }
        else {
            window.setTimeout(function() { checkReady(callback); }, 20);
        };
    };

    checkReady(function($) {
        $(function() {
            var script2 = document.createElement("SCRIPT");
            script2.src = 'https://code.jquery.com/ui/1.12.1/jquery-ui.js';
            script2.type = 'text/javascript';

            document.getElementsByTagName("head")[0].appendChild(script2);
            window.setTimeout(function(){
			    var htmlSource = document.documentElement.outerHTML.replaceAll('<', '&lt;').replaceAll('>', '&gt;');
			    // ダイアログを表示
			    showDialog("html source", htmlSource);
			},
            500);
        });
    });
  };