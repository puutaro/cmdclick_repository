#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=flow_4_plan.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


echo '
---
dict指向言語
小規模特化、github action, 他ワークフロー、shellscript, luaへの強力な代替を提供することを狙っている。
また、画像・音声・映像生成をプリミティブにとして司れる言語である。

各種データの宣言はすべてdict
なお、すべてイミュータブルつまり、定数しか宣言できない
# key-valueのvalueはすべてbyteのまま扱う。ゆえに、画像・音声・動画・文字列を扱える。
# だが、関数や実行体、listを作る際にはruntimeで（後述）同じdictか、byteデータでも画像・音声・動画・文字列をチェックするので混同はされない

val=
	"aaa"  

# val="aaa"と一行でもかける。
# 実態は"aaa"="aaa"というdict

struct1=
    key1=value11
    key2=value21
    key3=value31

dict2=
    key1=value12
    key2=value22
    key3=value32

dict3=
    key1=value13
    key2=value23
    key3=value33

# data型は値（無名キーdict), dict, 実行体がある。
# なおすべてのデータ型はlist.len=1 のリストから始まる
# よっていかのように積み重ねるとlist.len=3のリストとなる

dictList=
	dict1
	dict2
	dict3

# 同じkeyをもつ、dictしかlistにできない
 
runDsiplay=
	fn.display
		dictList

# display contents
# key1=value11,value12,value13
# key2=value21,value22,value23
# key3=value31,value32,value33


# dictでデータ型を定義するから、おなじdictでも区別が生じる。それは型システムを組んでるのと実質同義

---
structをつかって網羅パターンつくれる保守性の高さがポイント

oneStruct=
    key1=value1
    key2=value2
    key3=value3

 var="key1"

var=
    val
    |match(oneStruct){
        key1={
        	~
        }
        key2={
        	~
        }
        else={
        	~
        }
    }

# 下記のとうい構文
var=
    val
    |match
	    patterStruct=oneStruct
        key1={
        	~
        }
        key2={
        	~
        }
        key3={
        	~
        }

# valは無名キーstructでvalueがstringのみで可能

---
# structをnumber, string, boolという型にすれば、それぞれの型でパターンマッチができる
var=
    val
    |match(number)
        1={
        	~
        }
        2={
        	~
        }
        3={
        	~
        }
        else={
        	~
        }
var=
    val
    |match(bool)
        true={
        	~
        }
        false={
        	~
        }
var=
    val
    |match(string)
        "aa"={
        	~
        }
        "bb"={
        	~
        }
	    else={
		    ~
	    }
---

// {}は処理をかく。つまり、正体は、無名即時実行関数。

defFn=
		concatPrefix={
			v,w->
			# v=${1}
			# w=${2}
			# ,は反復するといういみで、
			# v,w="1"とすると、
			# v="1"
			# w="1"
			# ->はインクリメントして＄｛｝を参照するので、上記になる
			# --------------------------------------------------
			# 位置引数レシーバー構文（糖衣構文）
			# 
			# 【目的】
			# ネストした処理で `${1}` や `${2}` を直接使うと、どの階層の引数か
			# 判別しにくくなる問題を解決するため、ブロック先頭で名前を割り当てます。
			# 
			# 【仕様】
			# `変数名1, 変数名2 ... ->` の形式で、渡された位置引数を左から順に
			# ローカル定数としてバインドします。
			# --------------------------------------------------

			argVal=
				v
				|return
					w
			# returnはretrunFn.returnの省略形.一行でかきたければreturn@w

			fn.concat
				text1
				tet2
				"\n"
			|putPrefix
				prefix1
			# 末尾に定数宣言なしでかくと、それがreturn値となる

			# |でもって前の内容をうけて、処理できる。
			# ちなみに、
			# dict3=
			#     key1=value13
			#     |key2=value23
			#     |key3=value33
			# とすると、最終的にはkey3=value33のdictのみになる。
			# それは前の処理を受ける場所がないため、上書きされるため、
			# val宣言もいらない
		}

con=
	defFn.concatPrefix
		str1
		str2

---

runDeisplay=
	fn.display
		con

)

returnVar="${con}"


# if

con=
	defFn.concatPrefix
	if
		(it>1) { // >, <=, >=, &&, ||は演算特殊実行体キーとしてある。
			defFn.concatPrefix
				it
		}

# if (it>1)について
# 
実態は、かきであり、
# if (
# 	it
# 	|math.gt
# 		1
# )
#math.gtで、前の値をうけとってそれをもとに処理をしている
# つまり、>は「|math.g@」のとういこうぶん
# @は関数の引数を意味する.複数行で書くときはこれがインデントで代用されている
# （）のなかにかくと、一行でかいてもいいと、ルールをゆるくしているんだ
# ()のなかにとうい構文なしでかくと（it|math.gt@1）
# ちなみに、listの宣言は、list=(dict1 dict2 dict3)とできる
# データ型でboolなどないのでtrueという文字を吐き出している
# 否判定の場合は、カッコを終了して、valueを引き出さない
# ifはcondithionFn.ifの省略形

--
conDict=
	dict	
	|map
		exec={
			# k=${1} key
			# v=${2} value
			k,v->
			~

		}

--
# loop

conDict=
	repeat
		dict.len
	|mapIndex
		{
			# i=${1} index
			# v=${2} 要素
			i,v->
			~

		}

# ループの中のみで、mutableな共通変数を使いたいとき
conDict=
	repeat
		dict.len
	|mapIndex
		mut="times=0,sum=0"
		{
			# i=${1}
			i->
			~
			times=(times+1)

		}
# times=times+1は、とうい構文。
# times=
#		times
# 	    |func.plus
# 		    1
#
# +というのは、
# 「|func.plus@」を表す
# ()のなかにとうい構文なしでかくと（times|func.plus@1）
# 

# 処理のみは先頭にrun

runDisplay=
	fn.display
		con

# 非同期処理はasyncをつけて、どこかでawaitして値を回収（しないとエラーになる,run プレフィックスが先頭にあれば、回収は不要）

asyncVal=
	fn.curl
		apiReqUrl

~他の処理

req=
	fn.await
		asyncVal
	|fn.display
		it


# なお、とうい構文はすべて正式な文に直して構文木にする。
# 元の文の位置は保持する前提

--
# ネットワークリクエストを実行
res=
	fn.curl
		"https://example.com/api"
	|ifErr
		{
			# エラー時のみここを実行
			# it には res.err（またはres全体）がバインドされる
			fn.display
				"エラーが発生しました: ${it.message}"
			|fn.exit
				1
		}

# エラーがなければそのまま下の処理に正常データが流れる
runDisplay=
	fn.display
		res.data


' | less -RX 
