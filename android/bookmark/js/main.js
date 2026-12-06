
// Choose the input field.
let url = document.querySelector("[name='url']");
const httpPrefix = "http://";
const httpsPrefix = "https://";
const currentJsUrl = window.location.href;
let currentUrlList = currentJsUrl.replace(/^file:\/\//, '').split('/');
const parrentDirPath = currentUrlList.slice(0, currentUrlList.length - 1).join('/');
const urlHitoryFilePath = parrentDirPath + '/system/url/' + "cmdclickUrlHistory";
const bookmarkSaveFilePath = parrentDirPath + '/' + "cmdclickBookmark";
let view_bookmarksSection = document.querySelector(".view_bookmarks");

// Keeping bookmarked pages in local storage
if(typeof(localStorage.btn_bookmark) == "undefined"){
   localStorage.btn_bookmark = "";
}

function filterListByUrl(){
   let urlhistoryCon = jsFileSystem.readLocalFile(urlHitoryFilePath);
   return urlhistoryCon.split('\n').filter( function( line ) {
      const urlString = line.split('\t').at(-1);
       return urlString.startsWith(httpPrefix) || urlString.startsWith(httpsPrefix);
   });
}

let latestUrlStringRowsList = filterListByUrl();
let latestUrlStringRowFirst = latestUrlStringRowsList[0]
const latestUrlTitle = latestUrlStringRowFirst.split('\t').at(0);
const latestUrlString =  latestUrlStringRowFirst.split('\t').at(-1);

function addBookMarkLongClickListner(){
   var trigger = document.querySelectorAll(".url-launch");
   trigger.forEach(function(target) {
      target.addEventListener('long-press', function(e) {
         item = this.parentNode,
         itemTitle = item.querySelector(".url-launch").textContent;
         var result = window.confirm("delete ok?\n\t" + itemTitle);
         if(!result) return
         removeBookmark(this);
      });
   });
}


function bookmarkListClickListner(){
   var trigger = document.querySelectorAll(".url-launch");
   trigger.forEach(function(target) {
      target.addEventListener('click', function(e) {
         item = this.parentNode,
         itemURL = item.querySelector(".url-launch").dataset.link;
         let bookmarkContentsList = jsFileSystem.readLocalFile(bookmarkSaveFilePath).split('\n');
         let bookmarkExecludedList = bookmarkContentsList.filter( function( line ) {
            const urlString = line.split('\t').at(-1);
            return urlString !== itemURL
         });
         let clickedBookmarkList = bookmarkContentsList.filter( function( line ) {
            const urlString = line.split('\t').at(-1);
            return urlString === itemURL
         });
         let updatedBookmarkList = clickedBookmarkList.concat(bookmarkExecludedList);
         let updatedBookmarkContents = updatedBookmarkList.join('\n')
         jsFileSystem.writeLocalFile(
            bookmarkSaveFilePath,
            updatedBookmarkContents
         )
      });
   });
}

// function to render the bookmarks you've stored
function fetchBoookmark(){
   let bookmarkContents = jsFileSystem.readLocalFile(bookmarkSaveFilePath);
   if(!bookmarkContents) return
   // let arrayItems = localStorage.btn_bookmark.split("\n");
   let arrayItems = bookmarkContents.split("\n");
   arrayItems.length--;
   for(item of arrayItems){
      let itemSpli = item.split('\t');
      addBookmark(itemSpli[0], itemSpli[1]);
   }
}

window.onload = function() {
   fetchBoookmark();
   let mySiteTitle = document.getElementById('mySiteTitle');
   mySiteTitle.defaultValue = latestUrlTitle;
   
   let bookmarkUrl = document.getElementById('url');
   bookmarkUrl.value = latestUrlString;
   bookmarkListClickListner();
   addBookMarkLongClickListner();
};


function selectAllwhenFocus(focusedInput) {
   focusedInput.select();
}


function launchUrl(){
   // latestUrlString
   setTimeout(
      function(){
         document.location.href = latestUrlString;
      },
      100
   );
   return false
   // window.location = 'http://www.google.com';
   // window.location.assign("http://www.w3schools.com");
}


function checkVariltUrl(bookmarkContents){
   if(!bookmarkContents) return false;
   let arrayItems, adr, itemAdr;
   arrayItems = bookmarkContents.split('\n');
   adr = latestUrlString;
   adr = adr.replace(/http:\/\/|https:\/\//i, "");
   arrayItems.length--;
   for(item of arrayItems){
      itemAdr = item.split('\t')[1].replace(/http:\/\/|https:\/\//i,"");
      if(itemAdr != adr) continue
      return true;
   }
   return false
}
// listener for the form to submit
function saveTitleAndUrl(){
// Stop the page from refreshing after you submit the form.
   // e.preventDefault();
   let bookmarkContents = jsFileSystem.readLocalFile(bookmarkSaveFilePath);
   let patterURL = /https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{2,256}\.[a-z]{2,6}\b([-a-zA-Z0-9@:%_\+.~#?&//=]*)?/gi;
   let inputUrlTitle = document.querySelector("[name='mySiteTitle']").value;
   // this is Form and URL validation
   let duplicationTitleList = bookmarkContents.split('\n').filter( function( line ) {
      const urlTitle = line.split('\t').at(0);
      return urlTitle === inputUrlTitle
   });
   if(duplicationTitleList.length > 0){
      alert("you must specify unique site title");
      return
   }
   if(inputUrlTitle === ""){
      alert("you must fill the siteName input");
      return
   } else if(latestUrlString === ""){
      alert("you must fill the url input");
      return
   } else if(!patterURL.test(latestUrlString)){
      alert("you must enter a valid url");
      return
   }
   let check = checkVariltUrl(bookmarkContents)
   if(check == true){
      alert("This website is already bookmarked");
      return
   }
   // // If everything is in order, add the bookmark to local storage
   let writeBookmarkContents = inputUrlTitle + "\t" + latestUrlString + "\n" + bookmarkContents;
   jsFileSystem.writeLocalFile(bookmarkSaveFilePath, writeBookmarkContents)
   location.reload()
};



// Adding the bookmark functionality
function addBookmark(addName, addUrl){
   let dataLink = addUrl;
   
   // Once a bookmark is retrieved, it is displayed in a
   // div with a button to visit the link or url-launch it
   if(!addUrl.includes("http")){
      addUrl = "//" + addUrl;
   }
   let item = '<div class="btn_bookmark"><a class="url-launch" href="' + addUrl + '" target="_blank" data-link=' + dataLink + ">" + addName + "</a></div>"
   view_bookmarksSection.innerHTML += item;
   bookmarkListClickListner();
   addBookMarkLongClickListner();

}



// Perform the bookmark removal function

function removeBookmark(thisItem){
   let arrayItems = [],
   index,
   item = thisItem.parentNode,
   itemURL = item.querySelector(".url-launch").dataset.link;

   let bookmarkContents = jsFileSystem.readLocalFile(bookmarkSaveFilePath);
   if(!bookmarkContents) return
   let bookmarkContentsList = bookmarkContents.split('\n')
   let removedBookmarkContentsList = bookmarkContentsList.filter( function( line ) {
      const urlString = line.split('\t').at(-1);
      return urlString !== itemURL
   });
   let removedBookmarkContents = removedBookmarkContentsList.join("\n");

   jsFileSystem.writeLocalFile(
      bookmarkSaveFilePath,
      removedBookmarkContents
   )
   // bookmark Section should be updated
   view_bookmarksSection.removeChild(item);
}
