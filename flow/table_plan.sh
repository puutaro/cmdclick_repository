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
scriptFileName=table_plan.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
echo '

val="aaa"

dict1=
    @key1=value11
    @key2=value21
    @key3=value31

dict2=
    @key1=value12
    @key2=value22
    @key3=value32

dict2=
    @key1=value13
    @key2=value23
    @key3=value33

table=
	@${dict1}
	@${dict2}
	@${dict3}
 
runDsiplay=
	display
		@${table}

# display contents
# key1=value11,value12,value13
# key2=value21,value22,value23
# key3=value31,value32,value33
 
---


oneDict=
    @key1=value1
    @key2=value2
    @key3=value3

 var="key1"

var=
    match
        @${val}
        @ref=oneDict
        @key1={
        	~
        }
        @key2={
        	~
        }
        @else={
        	~
        }

---

csvTable=
	makeDictFromFile
		@${path}
		@","


' | less -RX
