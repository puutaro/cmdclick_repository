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
scriptFileName=flow_design.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


echo '
言語の位置
- 小規模特化の配線言語。汎用アプリ本体ではない
- ワークフロー、画像・映像・音声の工程、小さいデスクトップの「実行ボタンの中身」向き
- 設定ファイルそのものではない。直パースせず、実行して定数／JSON を出す
- Lua とは部分競合（埋め込み）。GitHub Actions より構文は自然だが、基盤までは超えない
- 強みは「関数次第で拡張」。コアは薄く、処理は関数とホスト

書き味
- @ は引数（arg）。: はさらに次へ
- JIS では @ : が Shift なし。US では両方 Shift 要る
- 縦に同じ拍で落ちる言語。: 連結は必ず改行
- 1行可は右辺が単一値／単一関数名のときだけ
- {} の中に名前付き xxxFunc= は禁止
- {} 自体が無名実行体。引数スロットにつき1つ
- {} の深さは2まで。同属性のネストは1段まで（if の中の if も1つまで）
- この制限は後から検査器で足せる

実行モデル
- 即時実行しない。定義してから run 系だけが発火
- ...Func は実行体。run... は入口専用で参照不可
- return... は戻り値。未使用エラーの対象外
- 変数は不変。再代入禁止
- 未知変数・未知引数・未使用変数はエラー（return / run は例外）
- null を実行するなら run 経由。でなければエラー
- トップレベルの発火対象はホストが指定するか、決めた入口1つ

値の型（3つ）
- Bytes … 文字列も画像も映像もこれ。形式は型にしない
- Dict … 順序付き不変マップ。配列にも map にもなる（Lua table に近い不変版）
- Exec … 実行体。import_path と context を持つ。循環 import 検出に使う
- Dict のネストはしない。二次元配列も言語の外。必要なら関数がバイトをそう解釈する
- Dict の値は当面テキスト Bytes。巨大なメディアは it で流す

@ 引数
- 小文字 @path @cond … 注釈。意味は関数が決める
- 先頭大文字 @Arg1 @Key … 呼び出し先への insert（新しい束縛。上書きではない）
- コアの特例は大文字だけ
- 追加注釈は末尾 Pascal を奨励（@checkNumMin condNumCheck）
- 引数の validation は後部（: など）以外は関数任せ
- 関数は arg_mode を持つ: map / variadic / sequence
- if の cond 列は sequence。複数 cond なら @type 必須。@type の範囲は次の @exec まで
- 書き方が関数で変わるのは弱点でもあり、関数志向の宿命
- 言語全体の定型は無いが、各関数は自分の定型をエラーで強制する

制御はすべて関数
- if は基本 @cond 一つ＋@exec。長い論理は前段関数か sequence 形式
- ifErr は常用。失敗したら枝へ
- getErr / getExtra は非常用（生データの観察）
- when … dict 禁止。枝のキーと @to を比較
- match … @from の dict の値と @to を比較
- 網羅: @else 無しなら未知値エラー。スクリプトとして保守性が高い
- キーは識別子でも "ok" でも ${otherval} でもよい。最終的に Bytes

Dict とコレクション
- 定義順を保持（実装は IndexMap＋Arc<[u8]>）
- makeDict / makeBulk / keyValue
- 1,2,3 や a,b,c もキー。並びが主なら bulk
- sortFunc でキー順。既定は定義順のまま
- map / filter / forEach / range / for / split はすべて関数
- range はブロックへ @Key @Val を insert
- for は件数が変数のとき用。常用は split＋range
- HashMap 単体は順序が無いので不向き。遅さの本体は巨大 Bytes のコピー

パイプラインの3口
- 関数の戻りは value / error / extra
- 成功: value あり、error なし。空成功は value=""
- 失敗: error あり、value は無視。既定でパイプライン停止
- extra はエラーではない合図（skipped など）。context に合流
- ソースの常用は : と ifErr。val, err, extra = は採用しない

ホストと公開
- ホストはソースをデータとして読まない。run して結果を取る
- 公開してよいのは定数 Bytes と、値が定数の Dict
- JSON に出せば各言語は既存デコーダで struct 化できる
- 大文字トップレベルを公開キーにする案あり（Con → con）
- 実行体は公開しない
' | less -XR 
