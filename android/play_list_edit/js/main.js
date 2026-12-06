
// Choose the input field.
let url = document.querySelector("[name='url']");
const httpsPrefix = "https://"
const youtubeStr = "youtube";
const currentJsUrl = window.location.href;
let currentUrlList = currentJsUrl.replace(/^file:\/\//, '').split('/');
const parrentDirPath = currentUrlList.slice(0, currentUrlList.length - 1).join('/');
const urlHitoryFilePath = parrentDirPath + '/' + "cmdclickUrlHistory";
const playListSaveFileName = "tubePlayList"
const playListSaveFilePath = "/storage/emulated/0/Documents/cmdclick/AppDir/default/tubePlayList"
let view_bookmarksSection = document.querySelector(".view_bookmarks");


function filterListByUrl(){
   let urlhistoryCon = jsFileSystem.readLocalFile(urlHitoryFilePath);
   return urlhistoryCon.split('\n').filter( function( line ) {
      const urlString = line.split('\t').at(-1);
       return urlString.startsWith(httpsPrefix) && urlString.includes(youtubeStr);
   });
}

let latestUrlStringRowsList = filterListByUrl();
let latestUrlStringRowFirst = latestUrlStringRowsList.at(0)

function tabHandlerforTitleOrUrl(latestUrlStringRowFirst, posi){
   try {
      return latestUrlStringRowFirst.split('\t').at(posi);
   } catch(e) {
      return  ""
   }
}
let latestUrlTitle = tabHandlerforTitleOrUrl(latestUrlStringRowFirst, 0)
let latestUrlString =  tabHandlerforTitleOrUrl(latestUrlStringRowFirst, -1)


// function to render the bookmarks you've stored
function fetchBoookmark(){
   let bookmarkContents = jsFileSystem.readLocalFile(playListSaveFilePath);
   if(!bookmarkContents) return
   // let arrayItems = localStorage.btn_bookmark.split("\n");
   let arrayItems = bookmarkContents.split("\n");
   arrayItems.length;
   for(item of arrayItems){
   	if(!item.includes("\t")) break
      let itemSpli = item.split('\t');
      addBookmark(itemSpli[0], itemSpli[1]);
   }
}

function saveSortedBookmark(){
   const sortedContents = [...document.querySelectorAll(".url-launch")].map((item) => {
     return item.textContent + "\t" + item.dataset.link
   }).join("\n")
   jsFileSystem.writeLocalFile(
      playListSaveFilePath,
      sortedContents
   )
}

// Perform the bookmark removal function

function removeBookmark(thisItem){

   let arrayItems = [],
   index,
   item = thisItem.parentNode,
   itemURL = item.querySelector(".url-launch").dataset.link;
   itemTitle = item.querySelector(".url-launch").textContent

   var result = window.confirm("delete ok?\n\t" + itemTitle);
   if(!result) {
      location.reload()
      return
   }

   let bookmarkContents = jsFileSystem.readLocalFile(playListSaveFilePath);
   if(!bookmarkContents) return
   let bookmarkContentsList = bookmarkContents.split('\n')
   let changedBookmarkContentsList = bookmarkContentsList.filter( function( line ) {
      const urlString = line.split('\t').at(-1);
      return urlString !== itemURL
   });
   let removedBookmarkContents = changedBookmarkContentsList.join("\n");

   jsFileSystem.writeLocalFile(
      playListSaveFilePath,
      removedBookmarkContents
   )
}


function sortableJsWrapper(){
   var el = document.getElementById('view_bookmarks');
   // var sortable = Sortable.create(el);
   var sortable = new Sortable(el, {
      delay: 100,
      removeOnSpill: true,
      onEnd: function (/**Event*/evt) {
         var target = evt.originalEvent.target;
         if (el !== target && !el.contains(target)) {
               removeBookmark(target)
               return false
         }
           // var items = evt.to.children;    // Get target's children
            var draggingItem = evt.from.parentNode
            var draggedItemURL = draggingItem.querySelector(".url-launch").dataset.link;
           var draggedItem = evt.to.parentNode,
            draggedItemURL = draggedItem.querySelector(".url-launch").dataset.link;
            if(evt.oldIndex === evt.newIndex) return
               saveSortedBookmark()
       },
   });
}

window.onload = function() {
   var headerHeight = document.getElementById("header").offsetHeight;
   document.getElementsByTagName("body")[0].style.marginTop = parseInt(headerHeight) + 10 + "px";
   sortableJsWrapper();
   fetchBoookmark();
   let mySiteTitle = document.getElementById('mySiteTitle');
   mySiteTitle.defaultValue = latestUrlTitle;
   document.getElementsByTagName("h2")[0].textContent = playListSaveFilePath;
};


function selectAllwhenFocus(focusedInput) {
   focusedInput.select();
}


function launchUrl(){
   setTimeout(
      function(){
         document.location.href = latestUrlString;
      },
      100
   );
   return false
}


// listener for the form to submit
function saveTitleAndUrl() {
   let bookmarkContents = jsFileSystem.readLocalFile(playListSaveFilePath);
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
   // // If everything is in order, add the bookmark to local storage
   let writeBookmarkContents = inputUrlTitle + "\t" + latestUrlString + "\n" + bookmarkContents;
   jsFileSystem.writeLocalFile(playListSaveFilePath, writeBookmarkContents)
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
   let item = '<li class="btn_bookmark"><a class="url-launch" href="' + addUrl + '" target="_blank" data-link=' + dataLink + ">" + addName + "</a></li>"
   view_bookmarksSection.innerHTML += item;
}
