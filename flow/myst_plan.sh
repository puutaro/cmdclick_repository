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
scriptFileName=myst_plan.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


con="$(echo '
---
struct指向言語「myst」
myst->my structｂの省略形
小規模特化、github action, 他ワークフロー、shellscript, luaへの強力な代替を提供することを狙っている。
また、画像・音声・映像生成をプリミティブに司れる言語である。
---

struct

各種データの宣言はすべてstruct
なお、すべてイミュータブルstructしか宣言できない

struct=
    key1=value11
    key2=value21
    key3=value31

# key-valueのvalueはstring, bool, number,byte。ゆえに、画像・音声・動画・文字列を扱える。
# 関数や実行体、listを作る際にはruntimeで（後述）同じstructか、byteデータでも画像・音声・動画を関数でチェックするので混同はされない

# ネストした構造体は扱えない
---
無名キーを持つstruct

val=
	"aaa"  

# val="aaa"と一行でもかける。
# 実態は_="aaa"という無名キーstruct

# blockを使用して下記のように書ける
# 後述するが、｛｝は即時実行体
val= {
	"aaa"  
}

val={"aaa" }
val={
	"aaa"
}

# number
val=1
val=11.23490

# bool
val=true
<al=false

# nul
val=nul
# nullはnumber, string, bool, byteのnull

---
うめこみstruct

struct
	_=
		key1=value1
		key2=value2
		key3=value3

呼び出し
struct.key1

# 下記はできない。
ネスト
struct
	_=
		key1={
			_=
				key11=value11
				key11=value12
		}
		key2=value2
		key3=value3

# 他のkeyの定義
# あくまで定数宣言（無名キー構造体）でしか定義できない
struct
	_=
		key1=value1
		key2=value2
		key3=value3
---
list

[]string
val=
	[
		"aaa"
		"bbb"
	]

# []のなかは、改行や空白を区切りとする。
# これは下記のように書ける
# val=[
	"aaa"  "bbb"
]
# val=["aaa"  "bbb"]

[]number
val=[1,2,3]

[]bool
val=[true,true,false]

# listは要素の型が揃っていることが要求される

---

# struct list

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

structList=
	[
		struct1
		struct2
		struct3
	]

# 同じkeyをもつ、structしかlistにできない
# とうい構文
# structaList=
	[struct1 struct2 struct3]
# structList=[struct1 struct2 struct3]
# []のなかは、改行や空白を区切りとする。
# 二次元配列は定義できない

---
# strct list direct wirte version
structList=
	[
		{
		    key1=value11
		    key2=value21
		    key3=value31
		}
		{
		    key1=value12
		    key2=value22
		    key3=value32
		}
		{
		    key1=value13
		    key2=value23
		    key3=value33
		}
	]
 
# {}は複数行で書く限定の即時実行体の定義
# {}は引数がないと、単なる値として見られる
# 下記のように書いても同じことstruct, struct1, struct3はkeyとしてはみられない
structList=
	[
		struct={
		    key1=value11
		    key2=value21
		    key3=value31
		}
		struct2={
		    key1=value12
		    key2=value22
		    key3=value32
		}
		struct3={
		    key1=value13
		    key2=value23
		    key3=value33
		}
	]

# 下記でもOK
structList=
	[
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
	]


---
構造体リストの定義は定数定義（無名キーstruct）のみで可能
これは、本言語のデータ構造をシンプルにし、可読性を上げるための方法だ。
後に上げる実行体や関数が入ると、型の推定が目視では難しいときが現れるため、それを回避するため。


---
実行体
即時実行関数
var={
	val2=
		def.porc("value")
		|def.putPrefix(it)
	return@val2
}

実行体のネストはあり

var=
	value
	|{
		inVal=
		def.proc(it)
		|{
			def.porc(inVal)
			|def.putPrefix(it)
		}
	}

関数宣言
// structは末尾にstructとつくため、区別できる
// {}は処理をかく。つまり、無名関数。複数行で書くときはこれがインデントで代用されている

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
			# この引数レシーバー構文があると、即時実行体とならず、呼び出し時に実行するものとなる

			argVal=
				v
				|return
					w
				# returnはretrunFn.returnの省略形.
				# |returnのばあいは、valのpipeから抜ける
				# 一行でかきたければreturn@w,もしくはreturn(w)

			return={
				fn.concat(text1 tet2 "\n")
					text1
					tet2
					"\n"
				|putPrefix
					prefix1
			}
			# この場合は、concatし、prefixを付けた値を返す．
			# 定数宣言なしの島が最後の島だとリターンを意味するので、下記のようにreurn=を省略できる。
				fn.concat(text1 tet2 "\n")
					text1
					tet2
					"\n"
				|putPrefix
					prefix1

				# |でもって前のstructをうけて、処理できる。
				# ちなみに、
				# struct3=
				#     key1=value13
				#     |key2=value23
				#     |key3=value33
				# とすると、最終的にはkey3=value33のstructのみになる。
				# それは前の処理を受ける場所がないため、上書きされるため、
		}
# 実行体は引数がないと、単なる返り値の型の値と見られるが、今回は引数が（v,w->）あるので、関数宣言
# 引数のない関数を宣言するには下記のように「_->」をつける
defFn=
	concatPrefix={
		_->
	}


# 呼び出し
con=
	defFn.concatPrefix
		str1
		str2

# これもとうい構文にできる
# defFn.concatPrefix(str1 str2)
---
引数がない関数を呼び出す時

con=home(_)
con=home@
# とも呼び出せる
# 通常は（）は改行して前段からindentずらすものだが、
# （）としたときは、syntax shugarで下記のように書ける
con=home()

---
実行のみの関数の呼び出し
# なお、返り値を要求せず、処理のみさせたい場合は「run」prefixをつける

runDisplay=
	print(str)


---
無名キーstructと名前キーありstructの違い

無名キーstructは一つの無名キーしかもてず、他の名前付きキーを持てない
前者を一般的に定数宣言と呼び、後者をstruct宣言と呼ぶ

無名struct
val="aa"
val=["aa" "bb"]

val=defFn.concatPrefix("prefix")
runDisplay=print("prefix")

名前キーstruct
struct=
	key2="aa"
	key2="bb"
	# 関数
	key6={
		v->
		~
	}
	# x 共存できない。静的解析でエラーになる
	"aa"

---
無名キーstructはメソッドを定義できる。

string=
	tirmSpace={
		_->
		i
		# itはstringの文字列
	}

呼び出し
var=
	" aa"
	|trimSpace()

複数定義

string,int,bool=
	tirmSpace={
		_->
		it
	}
# ,は反復宣言を可能にする記号。実質的に下記

<string>=
	tirmSpace={
		_->
		it
	}
<int>=
	tirmSpace={
		_->
		it
	}
<bool>=
	tirmSpace={
		_->
		it
	}


<[]string>=
	map={
		_->
		i
	}
<[]string>,<[]number>,<[]bool>=
	map={
		_->
		i
	}
<
	struct=
		key1=string
		key2=string
		key3=string
>=
	mapKeys={
		it
	}
<
	[]struct=
		key1=string
		key2=string
		key3=string
>=
	map={
		it
	}
method.register=
	type={
		struct=
			key1=string
			key2=string
			key3=string
	}
	run={
		mapKeys={
			it
		}
	}
---
structをつかって網羅パターンつくれる

oneStruct=
    key1=value1
    key2=value2
    key3=value3

 var="key1"

var=
    val
    |match
        oneStruct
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
	oneStruct|getKeys(_)

---
# structのvalueをリストで取得可能(ただし、型が揃っているときのみ)。
# listは型が揃っている必要がある


structKeys=
	oneStruct|getValues(_)

---

runDsiplay=
	fn.display
		structList
# とういこうぶん
runDisplay=fn.display(structList)

# display contents
# key1=value11,value12,value13
# key2=value21,value22,value23
# key3=value31,value32,value33

---
# モジュールシステム

- export file:put.st

defFn=
# _とkey名先頭につけると非公開（この場合、defFn内部でしか使えない）
# mapやmatchパターンでも
	_innerVal="a"
	concatPrefix={
			p->
			str=putFn.Prefix("p ${my._innerVal}")
			_defFn2.print(str)
		}
	_concatSuffix={
		s->
		putFn.Suffix("${my._innerVal} ${s}")
	}

# _と定数名を先頭につけると非公開
# 非公開定数で未使用はエラーとする
# この場合ファイル内部でしか使えない
_defFn2=
	print={
		v->
		fn.display(v)
	}

- import file

import defFn from ~/path/put

prefix="aa"

defFn.concatPrefix(prefix)

# このmystの場合、fileがちょうど、objectのような役割を持つ。
詳細は下記
例えば、
user.my
というファイルの中に、
name="Alice"
age=30
getName = {
    ->
    name
}
のように定義を書いておけば、ファイル自体が状態と処理を持つ一つの単位になる。
そして別ファイルから、
import user
したら、そのファイルの実行体・値・関数などが一つのまとまりとして扱われる。
これは一般的な「モジュール」というより、かなりオブジェクトに近い。
特に今回の
structのnestを禁止する
という制約とも相性がいい。
複雑な構造を一つの巨大structに押し込む代わりに、
user.my
order.my
config.my
api.my
のようにファイル境界そのものを構造の境界にする。
すると、
user.profile.address.city
みたいな巨大なデータ構造を作る代わりに、
user
profile
address
をそれぞれ別の実行単位・データ単位として分けられる。
しかも以前話していた仕様の、
importしたファイルを実行体として扱い、pathと実行体をメモリに保持して再利用する
という設計とも非常に綺麗につながる。
つまり myst は、
「structを無限にネストして巨大なオブジェクトを作る」方向ではなく、ファイルをオブジェクト境界として使う。

---
# if文

con=
	defFn.concatPrefix
	if (it>1) {
		# // >, <=, >=, &&, ||は演算特殊実行体キーとしてある。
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
# 		cond=(it>1)
		# // >, <=, >=, &&, ||は演算特殊実行体キーとしてある。
# 		run={ 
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
# （）のなかにかくと、{}を一行でかいてもいいと、ルールをゆるくしたヴァージョン
# ()のなかにとうい構文なしでかくと（it|math.gt@1）
# trueの場合のみ、次の引数ポジションにあるrun={}が実行される
# ifはcondithionFn.ifの省略形
# 下記のようにもかける
# 	if
# 		cond=(it>1)
# 		run={ 
# 			defFn.concatPrefix
# 				it
# 		}
		# (2<=it<=10){
		# 	~
		# }
		# else{

		# }

実態は、icondithionFn.if関数のほうで、
(true/false)と{}のペアを繰り返し受け取ることができるようになっている。

# 下記のように(true/false)括弧がないとエラーになる
# 関数の引数の(cond/run)ペアがあわないため。
# 	if
# 		run={ 
# 			defFn.concatPrefix
# 				it
# 		}
---

fast return

about pipe

var=
	value
	|if(it>0){
		return@it
	}
	def.proc(it)
	|{
		def.porc(inVal)
		|def.putPrefix(it)
	}

# return@itと最後のdef.putPrefix(it)で返される型は同一でなければならない

# about 実行体
var={
	val=def.porc("value")
	if(val <0){
		return@val
	}
	return@val2
}

# ネストしている実行体の場合は、大本の定数へ返す。

var={
	val=def.porc("value")
	if(val <0){
		{
			return@val
		}
	}
	return@val2
}

# 関数の場合は、関数に返すので、大元の定数にはいかない

func=
	echo={
		return@"aa"
	}

val=
	value
	|{
		val2="it"
		val3={
			echo@it
		}
		val3
	}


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
			return@""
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
			return ~
			# 値を要素に返しているのでconstructには返らない(早期リターンにはならない)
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
			return
			# 値を要素に返しているのでconstructには返らない(早期リターンにはならない)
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

---
while

watchValue=
	value
	|while
		mut={
			times=it
		}
		{
			times
			|if
				(times < 50){
					times=(times+1)
				}
				(100<times<200){
					contnue
				}
				else{
					return@times
				}
		}
	|culcFn.culc("(${it} + 1) / 10")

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

get err

res=
	fn.curl("https://example.com/api")
	|loadJson
		type={
			struct=
				key1=string
				key2=string
		}
	|it.get("contents")
	|ifErr {
			err->
			putErr("not foud: ${err}")
			return@""
		}

---
csv read
csvdata=
	fn.readCsvByList=
		type={
			struct=
				key1=string
				key2=string
				key3=string
		}
		csvPath=~
	}

csv.get(1).key1

--
csv write

fn.csvWrite(csvdata)

---

json read
json=
	fn.readJson=
		jsonPath=~
	}

val=json
	|jsonByteTo
		"key"="key1"
		"type"=string
val=json
	|jsonByteTo
		"key"="key2"
		"type"={
			[]struct=
				key21=string
				key22=number
				key23=bool
		}
val21=val.key21
val22=val.key22
val23=val.key23

val21=json
	|jsonByteTo
		key="key2.key21"
		type=string
# jsonを読み取り、nestしたjsonを上記のようにtype別に読み込む。
# 基本byteでそれを随時変換して取り込む。
# ネストしたvalueは使えないのでbyteとして受け取り、それを分解して取得する
# 指定したパスが存在しなかった場合nullかつ、ifErrやgetErrでエラーが取得できる
# nullは無名キー=nullってことなんだけど、いわば、val=nullってことだよ
# nullはstring, number bool, byteすべてのnull

--
jsonの生成

1
json.wirte
	"path"=~
	"key1"="saa"
	"key2.key21"="saa1"
	"key2.key22"=100
	"key2.key23"=["aa" "bb" "cc"]

2
jList=
	["aa" "bb" "cc"]

structList=
	[
		struct1=
			key3="cc"
			key4="cc"
			key5="cc"
		struct2=
			key3="cc"
			key4="cc"
			key5="cc"
		struct3=
			key3="cc"
			key4="cc"
			key5="cc"
	]

json.write
	path=~
	key1=jList
	key2="value2"
	key3=stcuctList

')"

desktop_path="${HOME}/Desktop"
if [ ! -d "${desktop_path}" ];then
	desktop_path="${HOME}/デスクトップ"
fi
struct_lang_plan_txt_path="${desktop_path}/share/temp/struct_lang_plan.txt"
echo -n "${struct_lang_plan_txt_path}" | xclip -selection c
echo "${con}" | tee "${struct_lang_plan_txt_path}" | less -RX 
