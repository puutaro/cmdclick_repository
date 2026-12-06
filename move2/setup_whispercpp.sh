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
scriptFileName=setup_whispercpp.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue
e=""
get_usr(){
	echo "${1}" \
		| awk '{
			split($0, path_array, "/")
			print path_array[3]
		}'
}
get_download_path(){
	local en_download_path="${1}/downloads"
	if [ -d "${en_download_path}" ];then
		echo "${en_download_path}"
		return
	fi
	local kana_download_path="${1}/ダウンロード"
	if [ -d "${kana_download_path}" ];then
		echo "${kana_download_path}"
		return
	fi
	echo "download path not found"
	exit 0
}
insert_str_to_file(){
	local insert_str="${1}"
	local file_path="${2}"
	echo "### $FUNCNAME"
	echo "${!insert_str@}: ${insert_str}"
	echo "${!file_path@}: ${file_path}"
	
	if [ -z "${insert_str}" ] \
		|| [ -z "${file_path}" ]; then
			return
	fi
	local is_insert_str=$(\
		cat "${file_path}" \
		| grep "${insert_str}"\
	)
	test -n "${is_insert_str}" \
	&& return
	echo "${insert_str}" >> ${file_path}
}
readonly USER_NAME="$(get_usr "/home/$(ls /home | tail -1 | tr -d '\n')")"
readonly HOME_PATH="/home/${USER_NAME}"
get_download_path "${HOME_PATH}"
readonly DOWNLOD_DIR_PATH="$(get_download_path "${HOME_PATH}")"
readonly GPU_INSTALL_DEB_URL="https://repo.radeon.com/amdgpu-install/7.2.3/ubuntu/noble/amdgpu-install_7.2.3.70203-1_all.deb"
# "https://repo.radeon.com/amdgpu-install/latest/ubuntu/noble/amdgpu-install_7.2.3.70203-1_all.deb"
readonly GPU_INSTALL_DEB_NAME="$(basename "${GPU_INSTALL_DEB_URL}")"
readonly INSTALL_GPU_DEB_PATH="${DOWNLOD_DIR_PATH}/${GPU_INSTALL_DEB_NAME}"

sudo apt-get update \
	&& sudo apt-get upgrade -y \
	&& sudo apt-get auto-remove -y || e=$?
sudo apt-get install -y libavcodec-dev libavformat-dev libavutil-dev libswresample-dev


echo "# amdgpu-install のダウンロード（Ubuntu 22.04の場合の例。24.04なら読み替えてください）"
rm -f "${INSTALL_GPU_DEB_PATH}"
wget "${GPU_INSTALL_DEB_URL}" \
	-O "${INSTALL_GPU_DEB_PATH}"
ls -l "${INSTALL_GPU_DEB_PATH}"
sudo chown "${USER_NAME}:${USER_NAME}" "${INSTALL_GPU_DEB_PATH}"
sudo chmod 777 "${INSTALL_GPU_DEB_PATH}"
sudo apt-get install -y "${INSTALL_GPU_DEB_PATH}"
# echo "# ROCmとライブラリのインストール"
# echo "# AI/機械学習用途には 'rocm' と 'pytorch' 関連を含めるのが確実です"
# sudo amdgpu-install --usecase=rocm --no-dkms -y
# sudo usermod -aG video,render "${USER_NAME}"

echo "# 2. 最小構成でROCmをインストール (依存関係エラーを避けるため最小限に絞る)"
sudo amdgpu-install --usecase=rocm,hip --no-dkms -y || e=$?
echo aa
sudo usermod -aG render $USER || e=$?
sudo usermod -aG video $USER || e=$?

echo "# 3. ユーザー権限と8700G用のおまじない"
insert_str_to_file \
	"export HSA_OVERRIDE_GFX_VERSION=11.0.0" \
	"${HOME_PATH}/.bashrc"
insert_str_to_file \
	"export PATH=$PATH:/opt/rocm/bin" \
	"${HOME_PATH}/.bashrc"

# スクリプトの現在のセッションにも環境変数を反映
export HSA_OVERRIDE_GFX_VERSION=11.0.0
export PATH=$PATH:/opt/rocm/bin

# GPUの情報が表示されれば成功
rocminfo

# GPUの負荷状況を確認するツール
rocm-smi

echo "# Step 2：ROCm 7.2.0 対応 PyTorch のインストール"
readonly VENV_DIR_PATH="$HOME/venv"
readonly VENV_PYTHON="$VENV_DIR_PATH/bin/python"
rm -rf "${VENV_DIR_PATH}"
# 仮想環境の作成（推奨）
python3 -m venv venv
source venv/bin/activate

# 必要なライブラリのインストール
pip install --upgrade pip
pip uninstall \
	-y \
	faster-whisper opencv-python
pip install --upgrade pip setuptools wheel
pip install faster-whisper opencv-python

# 現在のユーザーを「render」と「video」グループに追加（GPUへのアクセス権限付与）

# ------------------------------------------------------------
# Pythonバインディング（pywhispercpp）をGPU有効でインストール
# ------------------------------------------------------------
echo "Installing pywhispercpp with AMD GPU support..."
AMDGPU_TARGETS=gfx1103 GGML_HIPBLAS=ON pip install pywhispercpp

# ------------------------------------------------------------
# C++ 側の whisper.cpp ソースビルド（CLIでの検証用）
# ------------------------------------------------------------
readonly WHISPERCPP_DIR_PATH="${HOME}/whispercpp"
readonly WHISPERCPP_whisprcpp_DIR_PATH="${WHISPERCPP_DIR_PATH}/whisper.cpp"
if [ ! -d "${WHISPERCPP_whisprcpp_DIR_PATH}"  ];then
	rm -rf "${WHISPERCPP_DIR_PATH}"
	mkdir -p "${WHISPERCPP_DIR_PATH}"
	git clone https://github.com/ggml-org/whisper.cpp.git

fi
cd "${WHISPERCPP_whisprcpp_DIR_PATH}"


readonly WHISPERCPP_CLI_PATH="${WHISPERCPP_whisprcpp_DIR_PATH}/build/bin/whisper-cli"
# 8700G(gfx1103)向けにROCm(HIPBLAS)を有効化してビルド
if [ ! -f "${WHISPERCPP_CLI_PATH}" ];then
	rm -rf build
	# 2. 8700G(gfx1103)のGPU、およびmp4を直読みするためのFFmpegを「絶対有効」にして再構成
	AMDGPU_TARGETS=gfx1103 cmake -B build \
    -DGGML_HIP=ON \
    -DGGML_HIPBLAS=ON \
    -DCMAKE_PREFIX_PATH=/opt/rocm \
    -DCMAKE_C_COMPILER=/opt/rocm/llvm/bin/clang \
    -DCMAKE_CXX_COMPILER=/opt/rocm/llvm/bin/clang++ \
    -DWHISPER_FFMPEG=yes
    
	cmake --build build -j$(nproc) --config Release
fi

# モデルのダウンロード
readonly WHISPER_MODEL_DIR_PATH="${WHISPERCPP_whisprcpp_DIR_PATH}/models"
if [ ! -f "${WHISPER_MODEL_DIR_PATH}/ggml-base.bin" ];then
	bash ./models/download-ggml-model.sh base
fi
if [ ! -f "${WHISPER_MODEL_DIR_PATH}/ggml-tiny.bin" ];then
	bash ./models/download-ggml-model.sh tiny
fi
if [ ! -f "${WHISPER_MODEL_DIR_PATH}/ggml-large-v3-turbo.bin" ];then
	bash ./models/download-ggml-model.sh large-v3-turbo
fi

# 4. Python側の動作確認用の簡単なスクリプトを作成・実行
readonly whispercpp_output="$(\
python3 -c "
import os
os.environ['HSA_OVERRIDE_GFX_VERSION'] = '11.0.0'
from pywhispercpp.model import Model

try:
    print('Testing HIPBLAS(ROCm) backend via Python...')
    # 動作テスト。flash_attn=True で大容量メモリ環境を最適化
    model = Model('tiny', flash_attn=True)
    info = str(model.info)
    print(f'Model Info: {info}')
    # HIPBLAS が有効になっているかログ等の出力で判定（通常BLAS=1またはhipblasが関係します）
    print('SUCCESS: Python binding loaded successfully.')
except Exception as e:
    print(f'Error: {e}')"
)"
echo "${whispercpp_output}"

test -z "$(\
	echo "${whispercpp_output}" \
	| grep "Error:" \
)" || { echo "whisper.cpp Python binding err" && exit 1; }

echo "Setup complete. Run 'source ${VENV_DIR_PATH}/bin/activate' to enter the environment."

# 5. C++ CLI側での動作確認（手持ちのmp4ファイルを使用）
echo "Running C++ CLI Test with MP4 video..."

# ※テスト用のmp4ファイルのパスを指定してください。
# ここでは例として、ホームディレクトリにある「video.mp4」を指定しています。
readonly TEST_MP4_PATH="/mnt/bigvol/bigshare/娯楽/move/story_neta/hack_wirus/3hhack/3時間でハッキング実践入門_5min_0000_today_040000_20260512150845_20260512_150845_end_trim.mp4"

if [ ! -f "${TEST_MP4_PATH}" ]; then
    echo "警告: ${TEST_MP4_PATH} が見つからないため、CLIテストをスキップします。"
    echo "mp4ファイルを配置後、手動で以下のコマンドを実行してください。"
else
	 echo "WAVファイルを一切作成せず、mp4の音声をメモリ経由でGPUにダイレクト転送中..."
    # 動画ファイルのパスから拡張子を除いたベース名を作成
    readonly OUTPUT_BASE_PATH="${TEST_MP4_PATH%.*}"
    # 実行コマンド（出力オプションを追加）
     ffmpeg -y -i "${TEST_MP4_PATH}" -f wav -ar 16000 -ac 1 -c:a pcm_s16le -loglevel error - \
    | LD_LIBRARY_PATH=/opt/rocm/lib HSA_OVERRIDE_GFX_VERSION=11.0.0 ${WHISPERCPP_CLI_PATH} \
      -m models/ggml-large-v3-turbo.bin \
      -f - \
      -l ja \
      -ngl 0 \
      --flash-attn \
      --output-txt \
      --output-srt \
      -of "${OUTPUT_BASE_PATH}"

    echo "文字起こしが完了しました。"
    echo "出力ファイルは動画と同じ場所に保存されています："
    echo "  - テキスト: ${TEST_MP4_PATH}.txt"
    echo "  - 字幕ファイル: ${TEST_MP4_PATH}.srt"
fi