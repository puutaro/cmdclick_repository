$(function(){
  // Get the JSON of your twitter search, it helps to format these over at search.twitter.com
  $.getJSON('http://search.twitter.com/search.json?q=%40bocoup&callback=?', function(tweets){ 
    var $tweets = $('<ul>')          // The variable we'll store our tweets in

    for(var i = 0; i < 5; i++){      // Lets get five tweets. Change this to for(var i in tweets.results) get all available results

      var tweet = tweets.results[i], // A variable representing each tweet (for cleanliness sake)
          $tweet = $('<li>');	     // The variable we'll temporarily store each tweet in
    	
        // Ignore tweets from any of the @bocoup staff
        if(tweet.from_user != ('boazsender' || 'f1lt3r' || 'rwaldron' || 'figital' || 'natetassinari' || 'nicklovescode' || 'samclearman')){

          // Make the avatare, and append it to the $tweet
          $('<a/>', {
            href: 'http://twitter.com/' + tweet.from_user,
            html: '<img src="' + tweet.profile_image_url + '"/>'
          }).appendTo($tweet);
    		
          // Make the tweet text, and append it to the $tweet
          $('<span>', {
            className: 'content',
            html: '<strong><a href="http://twitter.com/' + tweet.from_user + '">@' + tweet.from_user + '</a>: ' + tweet.text + '</strong>'
          }).appendTo($tweet);
    		
          // Append the $tweet to the $tweets
          $tweet.appendTo($tweets);
        }

      // Append the $tweets to the DOM
      $tweets.appendTo('.twitter-posts')
    }
  });
});