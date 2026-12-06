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
scriptFileName=install_vulkan_whisper.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

#!/bin/bash
set -e

# 1. 必要なビルドツールのインストール
echo "Installing dependencies..."
sudo apt update
sudo apt install -y \
	git build-essential cmake python3-dev python3-pip libvulkan-dev vulkan-tools

# 2. Python仮想環境の作成
if [ ! -d "venv" ]; then
    python3 -m venv venv
fi
source venv/bin/activate

# 3. pywhispercppをVulkan有効状態でインストール
# pipがビルド時に環境変数を参照するように設定
echo "Installing pywhispercpp with Vulkan support..."
export GGML_VULKAN=1
pip uninstall pywhispercpp -y
GGML_VULKAN=1 pip install --upgrade pip
GGML_VULKAN=1 pip install whisper-cpp-python --no-cache-dir




# GGML_VULKAN=1 pip install pywhispercpp

# readonly WHISPERCPP_DIR_PATH="${HOME}/whispercpp"
# rm -rf "${WHISPERCPP_DIR_PATH}"
# mkdir "${WHISPERCPP_DIR_PATH}"
# cd "${WHISPERCPP_DIR_PATH}"
# rm -rf build
# git clone https://github.com/ggml-org/whisper.cpp.git
# cd whisper.cpp

# # 共有ライブラリ（libwhisper.so）をビルド
# cmake -B build -DBUILD_SHARED_LIBS=ON
# cmake --build build -j --config Release
# cd bindings/python
# pip install --force-reinstall .

# bash ./models/download-ggml-model.sh base
# bash ./models/download-ggml-model.sh tiny
# bash ./models/download-ggml-model.sh large-v3-turbo


# # 4. 動作確認用の簡単なスクリプトを作成
# readonly whispercpp_output="$(\
# python3 -c "
# import os
# os.environ['GGML_VULKAN'] = '1'
# from pywhispercpp.model import Model

# try:
#     print('Testing Vulkan backend...')
#     model = Model(model_path='tiny', n_threads=8)
#     # .info の中に Vulkan という文字列があるかチェック
#     info = str(model.info)
#     print(f'Model Info: {info}')
#     if 'Vulkan' in info:
#         print('SUCCESS: Vulkan is enabled.')
#     else:
#         print('WARNING: Vulkan was NOT detected in model info.')
# except Exception as e:
#     print(f'Error: {e}')"
# )"
# echo "${whispercpp_output}"
# test -z \
# 	"$(\
# 		echo "${whispercpp_output}"\
# 		| grep "Error:"
# )" || { echo "whisper.cpp err" && exit 1; }

# echo "Setup complete. Run 'source venv/bin/activate' to enter the environment."
# echo "Execute 'python3 test_whisper.py' to test the GPU loading."
