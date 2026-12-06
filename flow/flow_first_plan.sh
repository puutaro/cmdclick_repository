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
scriptFileName=flow_first_plan.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


echo '
testConFunc=
	importFunc
		@path="~"
		@Arg1=11
		@Arg2=22

conFunc=
	readFunc
	@con={
		argVal=
			return@{{ Arg1 }}
		returnVar=
			concat
				@arg1=text1
				@arg2=tet2
				@separator="\n"
			:Put.prefix
				@arg1=prefix1
	}

Con
	func.run
		@con="${testConFunc}"
	:if
		@cond="${it} > 1"
		@run={
			returnVar=
				func.run
					@func=${conFunc}
					@Arg3="${it}"
		}

runDeisplay=
	display
		@con="${con}"

returnVar="${con}"



変数志向・関数志向・構造化志向。import / return / if も含め、処理はすべて関数。関数を足せば言語を拡張できる。
即時実行はしない。まず実行体を定義し、実行は run 系関数だけが行う。即時実行したい場合も、それを行う関数として定義する。
値の種類は通常値、実行型、null。実行体と通常の文字列は型で区別する。
実行体の変数名は接尾辞 Func を付ける。例: testConFunc / conFunc / importFunc / readFunc。
run で始まる変数は実行入口専用。参照できない。${runDisplay} はエラー。未使用チェックもしない。
return で始まる変数は戻り値専用。未使用でもエラーにしない。例: returnVar / return@。
null を実行対象にする場合、run 経由でなければエラー。
未知変数・未知引数はエラー。未使用変数もエラー。ただし return... と run... は例外。
変数はすべてイミュータブル。再代入はできない。同じ名前への2回目の = はエラー。
@name は引数アノテーション。関数がその名前で値を受け取る。アノテーション自体に代入の意味はない。
先頭小文字の @arg1 @con @cond @run は「渡すだけ」。
先頭大文字の @Arg1 やブロック内の Arg1 は、呼び出し先実行体への新しい束縛（代入スロット）。既存変数の上書きではない。
{} は中に新しい処理を入れるためのブロック。遅延された実行体になる。
: は関数／実行体をつなぐパイプライン。実行そのものではなく、つなぎ合わせた新しい実行体を作る。
it はパイプラインの直前結果を指す組み込み。これと null 以外の未定義名はエラー。
関数が受け取らない @引数 は未知引数エラー。定義したのに使わない変数は未使用エラー。
return@{{ Arg1 }} は、その実行体の戻り値を Arg1 にする。
returnVar="${con}" のように、戻り値が既に値なら return@ なしで直接書いてよい。返るのは基本的にその値／実行体自体であり、暗黙には実行しない。
1行で書いてよいのは、右辺が単一の値または単一の関数名だけのとき。例: returnVar="${con}" / valAA="${val}" / valAA=func。
: で連結する場合は必ず改行する。1行での : 連結は禁止。
@引数 が付く関数呼び出しは、関数名の下にインデントして書く。
con のような Func なし変数は、一時的な組み立て結果として許可する。run... は実行入口、...Func は再利用する実行体定義。


' | less -RX 
