from langdetect import detect
import datetime

datetime_obj = datetime.datetime.strptime('2012-01-01 20:29:39', "%Y-%m-%d %H:%M:%S")
print(datetime_obj.strftime("%Y/%m/%d"))
# test_str = "War doesn't show who's right, just who's left."
# print(test_str[:10])
# lang = detect("War doesn't show who's right, just who's left.")
# print(lang)