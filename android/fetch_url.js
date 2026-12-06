(async () => {
    var response = await fetch('https://stackoverflow.com/questions/6375461/get-html-code-using-javascript-with-a-url');
    switch (response.status) {
        // status "OK"
        case 200:
            var template = await response.text();

            alert(template)
            break;
        // status "Not Found"
        case 404:
            console.log('Not Found');
            break;
    }
})();