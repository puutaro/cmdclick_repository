import newspaper
import traceback
import os

def is_empty(dir_path: str) -> bool:
    return len(os.listdir(dir_path)) >= 5


home_dir = os.environ['HOME']
pukt_path = f"{home_dir}/nltk_data/tokenizers/punkt"

if not is_empty(pukt_path):
	import nltk
	nltk.download('punkt')

url = "https://www.bloomberg.co.jp/"
# "https://news.ycombinator.com/"
# "https://www.bloomberg.co.jp/"
website = newspaper.build(url, memoize_articles = False, MAX_SUMMARY = 300)

for item in range(len(website.articles)):
	website_article = website.articles[item]
	website_article_url = website_article.url
	try:
		website_article.download()
		website_article.parse()
		website_article.nlp()
		print("記事[" + str(item) + "]: "+ website_article_url +" : " + website_article.summary + "\n")
	except Exception as e:
		print("記事[" + str(item) + "]: "+ website_article_url +" : " + "取得エラー"  + "\n")
		# print(traceback.format_exc())
		# break