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
scriptFileName=flow_3_plan.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


echo '
変数指向であり、関数指向であり、dict指向であり、ゆえに構造化指向。
key-valueですべてを表現する。
たんなる値は(key)-valueと言った感じ。
importや関数も基本的にkey-value.
importや関数はfunc実行体.
型として、dict, table, keyなしvalue。 keyが関数名、funcがvalueとなるfunc型がある。
コードが構造化され、可読性が高く、構造化データの処理に強い。
-でargやdictを定義。
:で関数や処理同士をつなげる。
関数による拡張が可能で、if文も関数



testConFunc=
	importFunc
		-"~"
		-Arg1=11
		-Arg2=22

conFunc=
	readFunc
		-con={
			argVal=
				arg1
				return
					-arg1
			returnVar=
				concat
					-text1
					-tet2
					-"\n"
				.PutPrefix
					-prefix1
		}

Con
	funcRun
		-con="${testConFunc}"
	.if
		-cond="${it} > 1"
		-run={
			returnVar=
				func.run
					-${conFunc}
					-Arg3="${it}"
		}

runDeisplay=
	display
		-"${con}"

returnVar="${con}"

---
各種データの宣言
なお、すべてイミュータブル

val="aaa"

dict1=
    -key1=value11
    -key2=value21
    -key3=value31

dict2=
    -key1=value12
    -key2=value22
    -key3=value32

dict2=
    -key1=value13
    -key2=value23
    -key3=value33

table=
	-${dict1}
	-${dict2}
	-${dict3}
 
runDsiplay=
	display
		-${table}

# display contents
# key1=value11,value12,value13
# key2=value21,value22,value23
# key3=value31,value32,value33

 
---
dictをつかって網羅パターンつくれる保守性の高さがポイント

oneDict=
    -key1=value1
    -key2=value2
    -key3=value3

 var="key1"

var=
    match
        -${val}
        -ref=oneDict
        -key1={
        	~
        }
        -key2={
        	~
        }
        -else={
        	~
        }

---

csvTable=
	makeDictFromFile
		-${path}
		-","


return=
	-key=value

' | less -RX 
