var link = document.createElement("link");
link.rel = "stylesheet";
link.type = "text/css";
link.onload = () => resolve();
link.href = 'https://maxcdn.bootstrapcdn.com/bootstrap/3.3.7/css/bootstrap.min.css';
document.getElementsByTagName("head")[0].appendChild(link);


function readyBootStrap(e){
    window.setTimeout(function(){
        bootbox.dialog({
          message: document.documentElement.outerHTML,
          closeButton: false,
          buttons: {
              "success": {
                 label: "Ok",
                 className: "btn-danger",
                 callback: function () {}
              }
          }       
      });
    },
    500)
};


function readyBootBox(e){
    var script3 = document.createElement("SCRIPT");
    script3.src = 'https://maxcdn.bootstrapcdn.com/bootstrap/3.3.7/js/bootstrap.min.js';
    script3.type = 'text/javascript';
    script3.onload = () => readyBootStrap();
    document.getElementsByTagName("head")[0].appendChild(script3);
};


function resolve(e){
  var startingTime = new Date().getTime();
  var script1 = document.createElement("SCRIPT");
    script1.src = 'https://ajax.googleapis.com/ajax/libs/jquery/1.9.1/jquery.min.js';
    script1.type = 'text/javascript';

    document.getElementsByTagName("head")[0].appendChild(script1);
    var checkReady = function(callback) {
        if (window.jQuery) {
            callback(jQuery);
        }
        else {
            window.setTimeout(function() { checkReady(callback); }, 20);
        }
    };

    checkReady(function($) {
        $(function() {
            var endingTime = new Date().getTime();
            var tookTime = endingTime - startingTime;
            var script2 = document.createElement("SCRIPT");
            script2.src = 'https://cdnjs.cloudflare.com/ajax/libs/bootbox.js/4.4.0/bootbox.min.js';
            script2.type = 'text/javascript';
            script2.onload = () => readyBootBox();
            document.getElementsByTagName("head")[0].appendChild(script2);
        });
    });
  };