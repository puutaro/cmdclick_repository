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
scriptFileName=dict_split_plan.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
echo '
Dict とコレクション
- 定義順を保持（実装は IndexMap＋Arc<[u8]>）
- makeDict / makeBulk / keyValue
- 1,2,3 や a,b,c もキー。並びが主なら bulk
- sortFunc でキー順。既定は定義順のまま
- map / filter / forEach / range / for / split はすべて関数
- range はブロックへ @Key @Val を insert
- for は件数が変数のとき用。常用は split＋range
- HashMap 単体は順序が無いので不向き。遅さの本体は巨大 Bytes のコピー


dict=
    split
        @str="${con}"
        @splitter=","
    :range
        @Key=${key}
        @Vel=${val}
        @exec={
            returnVal=
                keyValue
                    @key=${Key}
                    @val="prefix${Value}suffix"
        }

' | less -XR