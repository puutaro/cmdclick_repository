
from dateparser.search import search_dates
from gensim.summarization.summarizer import summarize
from gensim.summarization import keywords
from datetime import datetime
str1 = "Whurat UDAYA FILLING STATION MATTUPATTY ROAD MUNNAR 04865230318 ORIGINAL De DD De Da ED eH DAC Da a Da Oa DC Oa DO Dt Oe 29-MAY -2019 14:02:23 INVOICE NO: 292 i VEHICLE NO: NOT ENTERED (| NOZZLE NO : 1 f PRODUCT: PETROL RATE : 75.01 INR/Ltr VOLUME: 1.33 Ltr AMOUNT: 100.00 INR ek DA DH DE DC DE DRC DC DDC cok DE DC CDC DC DE DE S.T..No : 27430268741C M.S.T. No: 27430268741V pe TE ETA CT a DD OC DRE I BOC IE DOC Thank You! Visit Again"
str2 = """Always support the national rescue think tank,
Thank you very much.
Tomorrow (1/11) from 18:00 on YouTube Live
We will be holding an online public study session!
The online public study session is open to the public in its entirety.
so that non-members can watch in real time.
receive.

Delivery contents (planned)
1. About the goals of the National Rescue Think Tank in 2020
・Director's New Year's Greetings
・About political schedule
2. About the Noto Peninsula Earthquake
・About the government's earthquake disaster response
・About reconstruction measures
3. Questions from members, etc."""
str_test1 = """【面談日程確定】北村武之様｜ITプロパートナーズ 
受信トレイ

ITプロパートナーズ サポート事務局 6mvgumlqkky7ui.2w-2d6nreac.jpn136.bnc.salesforce.com 経由
2024/01/09 11:39 (2 日前)
To d.watabe@hajimari.inc, 自分

北村武之様
（Cc. 弊社 渡部）

お世話になっております。
ITプロパートナーズ サポート事務局 萩でございます。
このたびの能登半島地震で被害に遭われたみなさまに心よりお見舞い申し上げます。
皆さまの安全と一日も早い復旧、復興をお祈り申し上げます。

ご回答を頂戴致しまして誠にありがとうございました。
以下に、面談のご案内をお知らせいたしますのでご確認ください。"""
str_test = """[Interview schedule confirmed] Mr. Takeyuki Kitamura | IT Pro Partners
Inbox

IT Pro Partners Support Office 6mvgumlqkky7ui.2w-2d6nreac.jpn136.bnc.salesforce.com
2024/01/09 11:39 (2 days ago)
To d.watabe@hajimari.inc, myself

Mr. Takeyuki Kitamura
(Cc. Watanabe from our company)

We become indebted to.
This is Hagi from the IT Pro Partners Support Office.
We would like to express our deepest sympathies to everyone affected by the recent Noto Peninsula earthquake.
We pray for everyone's safety and speedy recovery and reconstruction.

Thank you very much for your reply.
Please see the information below for the interview.

━━━━━━━━━━━━━━━━━━
[Interview date and time]
2024/01/15 15:00～
*Required time: approximately 30-40 minutes

【manager】
Watanabe

[ZoomURL]
https://us06web.zoom.us/j/7559016758
Password: haji0226
━━━━━━━━━━━━━━━━━━

*If you wish to change the interview schedule, please contact us.
Please let us know of another possible date by replying to this email.
"""
dates = search_dates(str_test)
dates = [ date for date in dates if date[1].microsecond % 5 == 0 ]
if not dates:
  print("not exist")
print(dates[0][1])
print(datetime.now().second)

# summary=summarize(str_test, word_count=50)
# print(summary)
# print("-------")
# print(summarize(str_test, ratio=0.5))
# print("---")
# print(keywords(str_test))