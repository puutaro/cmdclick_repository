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
scriptFileName=flow_5_plan.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


con="$(echo '
---
struct指向言語
小規模特化、github action, 他ワークフロー、shellscript, luaへの強力な代替を提供することを狙っている。
また、画像・音声・映像生成をプリミティブにとして司れる言語である。
---

各種データの宣言はすべてstruct
なお、すべてイミュータブルつまり、定数しか宣言できない
# key-valueのvalueはstring, bool, number,byte。ゆえに、画像・音声・動画・文字列を扱える。
# だが、関数や実行体、listを作る際にはruntimeで（後述）同じstructか、byteデータでも画像・音声・動画・文字列をチェックするので混同はされない

val=
	"aaa"  

# val="aaa"と一行でもかける。
# 実態は_="aaa"というstruct

---
list

val=
	"aaa"
	"bbb"

# これは下記のようにとうい構文にできる
# val=("aaa"  "bbb")

---
struct

struct=
    key1=value11
    key2=value21
    key3=value31

struct2=
    key1=value12
    key2=value22
    key3=value32

struct3=
    key1=value13
    key2=value23
    key3=value33

# とうい構文で下記のようにかける
# struct1=(key1=value11 key2=value21 key3=value31)
# data型は値（無名キーstruct), struct, 実行体がある。
# なおすべてのデータ型はlist.len=1 のリストから始まる
# よっていかのように積み重ねるとlist.len=3のリストとなる

structList=
	struct1
	struct2
	struct3

# 同じkeyをもつ、structしかlistにできない
# とうい構文
# structaList=(struct1 struct2 struct3)

 
runDsiplay=
	fn.display
		structList
# とういこうぶん
runDisplay=fn.display(structList)

# display contents
# key1=value11,value12,value13
# key2=value21,value22,value23
# key3=value31,value32,value33


# structでデータ型を定義するから、おなじstructでも区別が生じる。それは型システムを組んでるのと実質同義

---
structをつかって網羅パターンつくれる保守性の高さがポイント

onestruct=
    key1=value1
    key2=value2
    key3=value3

 var="key1"

var=
    val
    |match
        onestruct
        key1={
        	k1,v->
        	~
        }
        key2={
        	k2,v->
        	~
        }
        else={
        	k3,v->
        	~
        }

# structはキー-value、キーの数、属性をもつ
# valueは型情報を情報に持つ。


---
# structのキーを指定することで、値を取得できる。


structValue=
	oneStruct|get("key1")

---
# structのキーをリストで取得可能。


structKeys=
	oneStruct|getKeys

---
# structのvalueをリストで取得可能(ただし、型が揃っているときのみ)。
# listは型が揃っている必要がある


structKeys=
	oneStruct|getValues

---


// 実行体（関数）の定義は、まつぎにFnとつける
// structは末尾にstructとつくため、区別できる
// {}は処理をかく。つまり、無名関.複数行で書くときはこれがインデントで代用されている数

defFn=
	testCon={
		fn.import
			path
	}

# とうい構文を用いれば、下記のようにかける((は関数の背後であれば、改行してインデントをずらして引数いちにする）
defFn=
	testCon={
		fn.import(path)
	}
# 一度importしたパスと実行体はメモリ空間に保存され、次回以降はそれを使いまわすので極めて高速に使用可能。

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
			# なお、listは（val1 val2 val3 ...)といったようにスペース区切りであって、カンマくぎりではない。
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
				# returnはretrunFn.returnの省略形.
				# |returnのばあいは、valのpipeから抜ける
				# 一行でかきたければreturn@w,もしくはreturn(w)
			fn.concat(text1 tet2 "\n")
				text1
				tet2
				"\n"
			|putPrefix
				prefix1

			# 変数宣言なしの島はリターンを意味する。
			# この場合は、concatし、prefixを付けた値を返す．
		}

con=
	defFn.concatPrefix
		str1
		str2

# これもとうい構文にできる
# defFn.concatPrefix(str1 str2)
# (str1 str2 "~")とリストに見えるが、実際に関数にリストを渡している

# |でもって前のstructをうけて、処理できる。
# ちなみに、
# struct3=
#     key1=value13
#     |key2=value23
#     |key3=value33
# とすると、最終的にはkey3=value33のstructのみになる。
# それは前の処理を受ける場所がないため、上書きされるため、
# val宣言もいらない

defFn=
	concatPrefix={
			putFn.Prefix("prefix1")
		}

---
変数指向であり、関数指向であり、struct指向であり、ゆえに構造化指向。
key-valueですべてを表現する。
たんなる値は(key)-valueと言った感じ。
importや関数も基本的にkey-value.
importや関数はfunc実行体.
関数には基本的にはグループ名末尾にfnやFnが必須
型として、struct, list, keyなしvalue。 keyが関数名、funcがvalueとなるfunc型がある。
コードが構造化され、可読性が高く、構造化データの処理に強い。
関数による拡張が可能で、if文も関数

import関数は型指定が必須

defFn=
	makeSt={
		fn.import
			type={
				struct=
					key1=string
					key2=string
			}
			path
	}

struct1=
	defFn.makeSt
struct.key1

# struct=とすると無名structとなり、宣言したstruct名.keyで返すことができる

---
# if文

con=
	defFn.concatPrefix
	if (it>1) { // !=, ==, >, <=, >=, &&, ||は演算特殊実行体キーとしてある。
		defFn.concatPrefix(it)
	}

runDeisplay=
	fn.display
		con

)

"${con}"

# if (について
# 
# 実態は、下記をとうい構文としたもの（（や｛が同じ行にあれば、引数とすべく改行してインデントをずらして元の文にする）
# con=
# 	defFn.concatPrefix
# 	if
# 		(it>1)
# 		run={ // >, <=, >=, &&, ||は演算特殊実行体キーとしてある。
# 			defFn.concatPrefix
# 				it
# 		}
 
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
# ちなみに、listの宣言は、list=(struct1 struct2 struct3)とできる
# データ型でboolなどないのでtrueという文字を吐き出している
# 否判定の場合は、カッコを終了して、valueを引き出さない
# ifはcondithionFn.ifの省略形

---
# fast return
# 関数中で早期リターンしたい場合は下記のように書く

defFn=
	curlAcesses={
		url->
		body=urlFn.curl(url)
		# 直前でerrがあった場合のみ反応するif
		ifErr {
			err ->
			putErr
				"failure to ${url} access: ${err}" # ${err}は直前のcurl関数で設定されたエラーメっセージ
		}
		if (body == "") {
			return ""
		}
		body
	}

varがないreturnはすべて実行体を早期リターンする


---
# map
construct=
	struct1
	|map {
			# k=${1} key
			# v=${2} value
			k,v->
			~

		}

# 実態は、下記のとうい構文(mapの後ろの{）
# 	|map
# 		run={
# 			# k=${1} key
# 			# v=${2} value
# 			k,v->
# 			~
# 		}
# 関数には直前の値をうけてメソッドのように発動するものがある。~fn.~というカタチをしておらず、引数や実行体がつくのですぐわかる。

---
# loop

construct=
	repeat
		struct1.len
	|mapIndex {
			# i=${1} index
			# v=${2} 要素
			i,v->
			~

		}

実態は、下記のとうい構文(mapIndexの後ろの{）
	|mapIndex
		exec={
			# i=${1} index
			# v=${2} 要素
			i,v->
			~
		}

---

# ループの中のみで、mutableな共通変数を使いたいとき
construct=
	repeat
		struct1.len
	|mapIndex
		mut={
			times=0
			sum=0
		} {
			# i=${1}
			i->
			~
			times=times|plus(1)

		}

# 実態は下記のとうい構文（｝の後ろの{）
	# |mapIndex
	# 	mut={
	# 		times=0
	# 		sum=0
	# 	} 
	# run={
	# 		# i=${1}
	# 		i->
	# 		~
	# 		times=times|plus(1)

	# 	}

# 【mut（可変領域）の制限仕様】
# ・mut ブロック内で宣言・更新できる変数は「無名キーstruct（単一の value / データ）」のみとする。
# ・mut 内でネストされた struct の定義、キーの追加・削除、実行体（fn）の再代入は不可（構文エラー）。
# ・更新は `times=times|plus(1)` のような値演算のみを許可する。
# 		times=times|plus(1)は
# times=
# 	times
# 	|plus(1)を一行でかいたもの
# "1"も１も文字列

---
# # 処理のみは先頭にrun

runDisplay=
	fn.display
		con

---
# 非同期処理はasyncをつけて、どこかでawaitして値を回収（しないとエラーになる,run プレフィックスが先頭にあれば、回収は不要）

asyncVal=
	fn.curl(apiReqUrl)

~他の処理

req=
	fn.await(asyncVal)
	|fn.display(it)


# なお、とうい構文はすべて正式な文に直して構文木にする。
# 元の文の位置は保持する前提

---
# ネットワークリクエストを実行
res=
	fn.curl("https://example.com/api")
	|ifErr {
			# エラー時のみここを実行
			# it には res.err（またはres全体）がバインドされる
			fn.display
				"エラーが発生しました: ${it.message}"
			|fn.exit(1)
		}
# 実態は、下記のとうい構文({について)
	# |ifErr
	# 	run={
	# 		# エラー時のみここを実行
	# 		# it には res.err（またはres全体）がバインドされる
	# 		fn.display
	# 			"エラーが発生しました: ${it.message}"
	# 		|fn.exit
	# 			1
	# 	}
# エラーがなければそのまま下の処理に正常データが流れる
runDisplay=
	fn.display(res.data)


---
csv read
isv=
	fn.readCsvByList=
		type={
			struct
				key1=string
				key2=string
				key3=string
		}
		csvPath=~
	}

csv.get(1).key1

i---
json read
json=
	fn.readJsonByList=
		type={
			struct
				key1=string
				key2={
					(string string)
				}
				key3=string
		}
		jsonPath=~
	}
json.key1

# 実行体は引数がないと、単なる返り値の型の値と見られる
# {
# 		(string string)
# 	}
# この場合はstring list

')"

desktop_path="${HOME}/Desktop"
if [ ! -d "${desktop_path}" ];then
	desktop_path="${HOME}/デスクトップ"
fi
struct_lang_plan_txt_path="${desktop_path}/share/temp/struct_lang_plan.txt"
echo -n "${struct_lang_plan_txt_path}" | xclip -selection c
echo "${con}" | tee "${struct_lang_plan_txt_path}" | less -RX 