#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=create_rds_to_s3_event_json.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
sourceIdentifier="edash-app-scope3-db-cluster-2024-06-25-17-31"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly current_time="$(date +"%Y-%m-%dT%I:%M:%SZ" -u)"
readonly identifer_prefix=$(tr -dc A-Za-z </dev/urandom | head -c 6; echo)
readonly id_suffix=$(tr -dc a-z0-9 </dev/urandom | head -c 6; echo)
# echo "${identifer_prefix}"
# exit 0
# "$((${RANDOM} % 10000))"
# exit 0
echo '{
      "version": "0",
      "id": "'${id_suffix}'1d-09fe-7953-6fc5-67aa94123456",
      "detail-type": "RDS DB Cluster Snapshot Event",
      "source": "aws.rds",
      "account": "104531729052",
      "time": "'${current_time}'",
      "region": "ap-northeast-1",
      "resources": [
          "arn:aws:rds:ap-northeast-1:104531729052:cluster-snapshot:rds:'${sourceIdentifier}'"
      ],
      "detail": {
          "EventCategories": [
              "backup"
          ],
          "SourceType": "CLUSTER_SNAPSHOT",
          "SourceArn": "arn:aws:rds:ap-northeast-1:104531729052:cluster-snapshot:rds:'${sourceIdentifier}'",
          "Date": "'${current_time}'",
          "Message": "Automated cluster snapshot created",
          "SourceIdentifier": "rds:'${sourceIdentifier}'",
          "EventID": "RDS-EVENT-0169"
      }
  }' | jq -r .  | xclip -selection c
con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo "${con}"  | xclip -selection c
