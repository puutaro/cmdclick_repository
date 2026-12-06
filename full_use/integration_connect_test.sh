#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=integration_connect_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
test_project="re"
containar_up_on=0
catalog_server_on=0
recommend_server_on=0
POD_NUM_RECO=0
POD_NUM=0
TEST_OUTPUT=--test_output=all
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

SEVICE_NAME_CATA="catalog"
SEVICE_NAME_RECO="recommend"
HTTP_PORT_CATA=50054
GRPC_PORT_CATA=50060
HTTP_PORT_RECO=50056
GRPC_PORT_RECO=50057
MYSQL_HOST="127.0.0.1"
MYSQL_USERNAME="takeyuki.kitamura"
MYSQL_PASSWORD=1621
CATALOG_BEARER_TOKEN="eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJpbnRlcm5hbC10ZXN0MiIsImlzcyI6ImpwLmZseXdoZWVsLnNpZWJvbGQiLCJpYXQiOjE2NTUxNjcwMDQsImFwaV92ZXJzaW9uIjoidjEiLCJwZXJtaXNzaW9ucyI6InNlYXJjaCx3LWNhdGFsb2cscmVjb21tZW5kIn0.Gkh1-c8W9V-EV8gX321W6HLgkvn3qxSpCe-p9TzrxsA"

case "${containar_up_on}" in 
	"1")
		catalog_server_on=0
		monorepo_path="${HOME}/Desktop/share/workspace/flywheel-jp/monorepo"
		flysiebld_path="${monorepo_path}/flywheel/siebold"
		cd ${flysiebld_path}
		AWS_PROFILE=saml_flywheel_opal docker-compose up -d web mysql pulsar redis

		cd ${monorepo_path}
		exit 0
		;;
esac

JWT_SECRET="eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJpbnRlcm5hbC10ZXN0MiIsImlzcyI6ImpwLmZseXdoZWVsLnNpZWJvbGQiLCJpYXQiOjE2NTUxMTY5MTUsImFwaV92ZXJzaW9uIjoidjEiLCJwZXJtaXNzaW9ucyI6IjA2MDAifQ.GWW3Yhqvna_X1sOPXmqKqVUmIfoF2ZtBkAmDsN7pOpM"
case "${catalog_server_on}" in 
	"1")
		setting_cmd="bazel run //java/main/jp/flywheel/siebold/catalog:app \
					--jvmopt=-Dmicronaut.server.port=8081 \
					--jvmopt=-Dgrpc.server.port=50060 \
					--jvmopt=-Dmicronaut.environments=dev \
					--jvmopt=-DPULSAR_URL=pulsar://localhost:6650/ \
					--jvmopt=-DPULSAR_JWT="${JWT_SECRET}" \
					--jvmopt=-DPULSAR_CA_CERT_PATH=test \
					--jvmopt=-DSTOP_INDEXER=true \
					--jvmopt=-DMYSQL_HOST=localhost \
					--jvmopt=-DMYSQL_USERNAME=${MYSQL_USERNAME} \
					--jvmopt=-DMYSQL_PASSWORD=${MYSQL_PASSWORD} \
					--java_debug"
		# setting_cmd_env="
		# export PULSAR_URL=pulsar://localhost:6650 
		# export PULSAR_JWT="${JWT_SECRET}" 
		# export PULSAR_CA_CERT_PATH=test 
		# export STOP_INDEXER=false 
		# export MYSQL_HOST=${MYSQL_HOST} 
		# export MYSQL_USERNAME=${MYSQL_USERNAME} 
		# export MYSQL_PASSWORD=${MYSQL_PASSWORD} 
		# "
		# setting_cmd="
		# bazel run //java/main/jp/flywheel/siebold/catalog:app \
		# --jvmopt=-Dmicronaut.server.port=8081 \
		# --jvmopt=-Dgrpc.server.port=${GRPC_PORT_CATA} \
		# --jvmopt=-Dmicronaut.environments=dev \
		# --java_debug"
		# echo "${setting_cmd_env}"
		# ${setting_cmd_env}
		echo "${setting_cmd}"
		${setting_cmd}
		exit 0
		;;
esac
case "${recommend_server_on}" in 
	"1")
		setting_cmd_env="
		export MYSQL_HOST=${MYSQL_HOST}
		export MYSQL_USERNAME=${MYSQL_USERNAME}
		export MYSQL_PASSWORD=${MYSQL_PASSWORD}
		export GRPC_CATALOG_HOST=localhost
		export GRPC_CATALOG_PORT=${GRPC_PORT_CATA}
		export REDIS_URL=redis://localhost:6379
		export PULSAR_URL=pulsar://localhost:6650
		export PULSAR_JWT="${JWT_SECRET}"
		export PULSAR_CA_CERT_PATH=test
		export MY_POD_NAME=$USER
		"
		setting_cmd="bazel run //java/main/jp/flywheel/siebold/recommend:app \
		--jvmopt=-Dmicronaut.server.port=8083 \
		--jvmopt=-Dgrpc.server.port=${GRPC_PORT_RECO} \
		--jvmopt=-Dmicronaut.environments=dev \
		--jvmopt=-Daws.region=ap-northeast-1 \
		--jvmopt=-Daws.profile=saml_flywheel_opal \
		--java_debug"
		# setting_cmd="kubectl -n siebold --context=opal-staging port-forward pod/${SEVICE_NAME_RECO}-${POD_NUM_RECO} ${GRPC_PORT_RECO}:50051 ${HTTP_PORT_RECO}:${HTTP_PORT_RECO}"
		echo "${setting_cmd_env}"
		${setting_cmd_env}
		echo "${setting_cmd}"
		${setting_cmd}
		exit 0
		;;
esac


case "${test_project}" in 
		"ca")
			# --test_env=HTTP_${SEVICE_NAME^^}_BASE_URL='http://localhost:${HTTP_PORT}' \
			EXEC_TEST_CMD="bazel test //java/test/jp/flywheel/siebold/integration:${SEVICE_NAME}_tests \
			  --test_arg=--include-package=jp.flywheel.siebold.integration.catalog.grpc \
			  --cache_test_results=no \
			  --test_env=GRPC_${SEVICE_NAME_CATA^^}_HOSTNAME=localhost \
			  --test_env=GRPC_${SEVICE_NAME_CATA^^}_PORT=${GRPC_PORT_CATA} \
			  --test_env=CATALOG_BEARER_TOKEN=${CATALOG_BEARER_TOKEN} \
			  --test_env=TEST_PROJECT=internal-test2"
			 ;;
		"re")
			EXEC_TEST_CMD="bazel test //java/test/jp/flywheel/siebold/integration:${SEVICE_NAME_RECO}_tests ${TEST_OUTPUT} \
				--test_arg=--include-package=jp.flywheel.siebold.integration.recommend.grpc \
			  --cache_test_results=no \
			  --test_env=GRPC_${SEVICE_NAME_CATA^^}_HOSTNAME=localhost \
			  --test_env=GRPC_${SEVICE_NAME_CATA^^}_PORT=${GRPC_PORT_CATA} \
			  --test_env=CATALOG_BEARER_TOKEN=${CATALOG_BEARER_TOKEN} \
			  --test_env=GRPC_${SEVICE_NAME_RECO^^}_HOSTNAME=localhost \
			  --test_env=GRPC_${SEVICE_NAME_RECO^^}_PORT=${GRPC_PORT_RECO} \
			  --test_env=RECOMMEND_BEARER_TOKEN=${CATALOG_BEARER_TOKEN} \
			  --test_env=MYSQL_HOST=${MYSQL_HOST} \
			  --test_env=MYSQL_USERNAME=${MYSQL_USERNAME} \
			  --test_env=MYSQL_PASSWORD=${MYSQL_PASSWORD} \
			  --test_env=TEST_PROJECT=internal-test2"
			  ;;
esac

echo "${EXEC_TEST_CMD}"
${EXEC_TEST_CMD}
