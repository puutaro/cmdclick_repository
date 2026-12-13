#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="WAIT_SEC:NUM=!1..100000!60"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=sleep_destroy_virsh.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
machin1=bubuntu24.04_capture
machin2=bubuntu2404_capture2
machin3=""
machin4=bubuntu24.04_capture4
WAIT_SEC=14401
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# 待機秒数（必要に応じて変更）

# 対象マシンの変数（空のものは自動的にスキップされます）

# 値が入っている変数だけを配列にまとめる
targets=()
for vm in "$machin1" "$machin2" "$machin3" "$machin4"; do
  if [[ -n "$vm" ]]; then
    targets+=("$vm")
  fi
done

# 1つ以上指定がある場合のみ sleep して destroy を実行
if (( ${#targets[@]} > 0 )); then
  echo "以下のVMを ${WAIT_SEC} 秒後に強制停止します: ${targets[*]}"
  sleep "$WAIT_SEC"

  for vm in "${targets[@]}"; do
    exit 1
    virsh destroy "$vm"
  done
else
  echo "停止対象のVMが指定されていません。"
fi
