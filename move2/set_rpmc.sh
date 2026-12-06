#!/bin/bash

### LABELING_SECTION_START
# amd cuta env for move proc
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
scriptFileName=set_rpmc.sh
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
	&& sudo apt-get auto-remove -y

echo "# amdgpu-install のダウンロード（Ubuntu 22.04の場合の例。24.04なら読み替えてください）"
echo aa
rm -f "${INSTALL_GPU_DEB_PATH}"
echo bb
wget "${GPU_INSTALL_DEB_URL}" \
	-O "${INSTALL_GPU_DEB_PATH}"
ls -l "${INSTALL_GPU_DEB_PATH}"
sudo chown "${USER_NAME}:${USER_NAME}" "${INSTALL_GPU_DEB_PATH}"
sudo chmod 777 "${INSTALL_GPU_DEB_PATH}"
sudo apt install "${INSTALL_GPU_DEB_PATH}"
# echo "# ROCmとライブラリのインストール"
# echo "# AI/機械学習用途には 'rocm' と 'pytorch' 関連を含めるのが確実です"
# sudo amdgpu-install --usecase=rocm --no-dkms -y
# sudo usermod -aG video,render "${USER_NAME}"

# 2. 最小構成でROCmをインストール (依存関係エラーを避けるため最小限に絞る)
sudo amdgpu-install --usecase=rocm,hip --no-dkms -y

# 3. ユーザー権限と8700G用のおまじない
insert_str_to_file \
	"export HSA_OVERRIDE_GFX_VERSION=11.0.0" \
	"${HOME_PATH}/.bashrc"
insert_str_to_file \
	"export PATH=$PATH:/opt/rocm/bin" \
	"${HOME_PATH}/.bashrc"
# GPUの情報が表示されれば成功
rocminfo

# GPUの負荷状況を確認するツール
rocm-smi

# Step 2：ROCm 7.2.0 対応 PyTorch のインストール
readonly VENV_PYTHON="$HOME/venv/bin/python"
rm -rf $HOME/venv/lib/python3.12/site-packages/~orch*
# ${VENV_PYTHON} \
# 	-m \
# 	pip uninstall \
# 		faster-whisper \
# 		torchvision torchaudio \
# 		torch \
# 		|| e=$?
${VENV_PYTHON} \
	-m \
	pip install\
		onnxruntime-rocm \
		opencv-python
${VENV_PYTHON} \
	-m \
	pip install \
	--index-url https://download.pytorch.org/whl/rocm7.2 \
    --extra-index-url https://pypi.org/simple \
	--index-url https://download.pytorch.org/whl/rocm7.2 \
    --extra-index-url https://pypi.org/simple \
    torch torchvision torchaudio triton \
    --upgrade
# ${VENV_PYTHON} \
# 	-m \
# 	pip install \
# 	https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2/torch-2.9.1+rocm7.2.0.lw.git7e1940d4-cp312-cp312-linux_x86_64.whl \
# 	https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2/torchvision-0.24.0+rocm7.2.0.gitb919bd0c-cp312-cp312-linux_x86_64.whl \
# 	https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2/torchaudio-2.9.0+rocm7.2.0.gite3c6ee2b-cp312-cp312-linux_x86_64.whl \
# 	https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2/triton-3.5.1+rocm7.2.0.gita272dfa8-cp312-cp312-linux_x86_64.whl

${VENV_PYTHON} -c "
import torch
print('Torch version:', torch.__version__)
print('CUDA(HIP) available:', torch.cuda.is_available())
if torch.cuda.is_available():
    print('Device:', torch.cuda.get_device_name(0))
"
test -n "$(\
	${VENV_PYTHON} \
	-c "
import torch
print('CUDA(HIP) available:', torch.cuda.is_available())
	"| grep True\
)" || { echo "cuda(HIP) not working" && exit 1; }
test -n "$(\
	${VENV_PYTHON} -c "
import torch
if torch.cuda.is_available():
    print('Device:', torch.cuda.get_device_name(0))
	"| grep 'AMD Radeon' |  grep 'Graphics'\
)" || { echo "AMD Radeon Graphics not working" && exit 1; }

# Step 3：WhisperX ROCm fork のインストール
readonly WHISPERX_INSTALL_DIR_PATH="${HOME}/whisperx"
rm -rf "${WHISPERX_INSTALL_DIR_PATH}"
mkdir -p "${WHISPERX_INSTALL_DIR_PATH}" \
	&& cd "${WHISPERX_INSTALL_DIR_PATH}"
git clone -b rocm https://github.com/paralin/whisperX-rocm.git
cd whisperX-rocm

# 1. whisperx が要求する、torch 以外の主要依存ライブラリを事前に個別インストール
#    ※ バージョン固定の競合を避けるため、一旦単体で入れます
${VENV_PYTHON} -m pip install \
    "faster-whisper>=1.1.1" \
    "nltk>=3.9.1" \
    "transformers>=4.48.0"

# 2. バージョン不整合を起こしているライブラリを、whisperxの要求に合わせて上書き
${VENV_PYTHON} -m pip install \
    "av<16.0.0" \
    "numpy<2.1.0,>=2.0.2" \
    "pandas<2.3.0,>=2.2.3" \
    "pyannote-audio<4.0.0,>=3.3.2"
# --no-deps でROCm版torchが上書きされるのを防ぐ
${VENV_PYTHON} \
	-m \
	pip install -e . --no-deps || e=$?


# Step 4：ctranslate2 ROCm版のビルド（ソースビルド）
sudo apt-get install -y cmake libopenblas-dev
cd "${WHISPERX_INSTALL_DIR_PATH}"
git clone --recurse-submodules https://github.com/paralin/ctranslate2-rocm.git
cd ctranslate2-rocm
git checkout rocm
mkdir -p build && cd build

cmake .. \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DWITH_HIP=ON \
  -DWITH_MKL=OFF \
  -DWITH_OPENBLAS=ON \
  -DCMAKE_HIP_ARCHITECTURES=gfx1151 \
  -DCMAKE_BUILD_TYPE=Release \
  -DOPENMP_RUNTIME=COMP \
  -DCMAKE_HIP_COMPILER=/opt/rocm/lib/llvm/bin/clang++ \
  -DCMAKE_CXX_COMPILER=/opt/rocm/lib/llvm/bin/clang++ \
  -DCMAKE_C_COMPILER=/opt/rocm/lib/llvm/bin/clang \
  -DCMAKE_PREFIX_PATH=/opt/rocm \
  -DBUILD_CLI=OFF \
  -DCMAKE_CXX_FLAGS="-Wno-deprecated-literal-operator" \
  -DCMAKE_C_FLAGS="-Wno-deprecated-literal-operator"

sed -i 's/model\.use_flash_attention(),$/model.use_flash_attention()/' \
  ${WHISPERX_INSTALL_DIR_PATH}/ctranslate2-rocm/src/layers/whisper.cc

sed -i 's/_use_flash_attention,$/_use_flash_attention/' \
  ${WHISPERX_INSTALL_DIR_PATH}/ctranslate2-rocm/src/layers/transformer.cc
make -j$(nproc)
sudo make install
sudo ldconfig

cd ${WHISPERX_INSTALL_DIR_PATH}/ctranslate2-rocm/python
${VENV_PYTHON} -m \
	pip install pybind11
${VENV_PYTHON} -m \
	pip install -r install_requirements.txt

export LD_LIBRARY_PATH=/opt/rocm/lib:/opt/rocm/lib64
export CTRANSLATE2_ROOT=/usr/local
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH

${VENV_PYTHON} -m \
	pip install . --no-build-isolation

sudo apt install -y libomp-dev
sudo ln -s /lib/x86_64-linux-gnu/libomp.so.5 /lib/x86_64-linux-gnu/libomp.so \
|| e=$?
sudo ldconfig
cd ${HOME}
readonly ctranslate2_output=$(\
	${VENV_PYTHON} -c "
import ctranslate2
print(ctranslate2.__version__)
print('CUDA devices:', ctranslate2.get_cuda_device_count())
")
test -n "$(
	echo "${ctranslate2_output}"\
	| grep "CUDA devices: 1"\
)" || { echo "'CUDA devices: 1' not found" && exit 1; }


# Step 5：互換性パッチの適用

# Any のインポートを追加
sed -i '1s/^/from typing import Any\n/' \
  ~/venv/lib/python3.12/site-packages/pyannote/audio/core/io.py

# AudioMetaData を Any に置換
sed -i 's/) -> torchaudio\.AudioMetaData:/) -> Any:/' \
  ~/venv/lib/python3.12/site-packages/pyannote/audio/core/io.py
sed -i 's/info : torchaudio\.AudioMetaData/info : Any/' \
  ~/venv/lib/python3.12/site-packages/pyannote/audio/core/io.py

${VENV_PYTHON} << EOF
import re
filepath = "/home/$USER/venv/lib/python3.12/site-packages/pyannote/audio/core/io.py"
with open(filepath, 'r') as f:
    content = f.read()
# 8スペースインデントのパターン
old = "        backends = (\n            torchaudio.list_audio_backends()\n        )  # e.g ['ffmpeg', 'soundfile', 'sox']\n        backend = \"soundfile\" if \"soundfile\" in backends else backends[0]"
new = '        backend = "soundfile"'
content = content.replace(old, new)
# 12スペースインデントのパターン
old2 = "            backends = (\n                torchaudio.list_audio_backends()\n            )  # e.g ['ffmpeg', 'soundfile', 'sox']\n            backend = \"soundfile\" if \"soundfile\" in backends else backends[0]"
new2 = '            backend = "soundfile"'
content = content.replace(old2, new2)
with open(filepath, 'w') as f:
    f.write(content)
print("Done")
EOF

sed -i 's/torchaudio\.list_audio_backends()/["soundfile"]/g' \
  ~/venv/lib/python3.12/site-packages/speechbrain/utils/torch_audio_backend.py

${VENV_PYTHON} << EOF
filepath = "/home/$USER/venv/lib/python3.12/site-packages/pyannote/audio/tasks/segmentation/mixins.py"
with open(filepath, 'r') as f:
    content = f.read()
content = content.replace(
    'from torchaudio import AudioMetaData',
    'from types import SimpleNamespace\ndef AudioMetaData(**kwargs): return SimpleNamespace(**kwargs)'
)
with open(filepath, 'w') as f:
    f.write(content)
print("Done")
EOF

# 5-5. lightning_fabric: weights_only エラー
# sedで適用する場合
CLOUD_IO=~/venv/lib/python3.12/site-packages/lightning_fabric/utilities/cloud_io.py
sed -i 's/        return torch\.load(/        if weights_only is None:\n            weights_only = False\n        return torch.load(/' "$CLOUD_IO"

# 5-6. pyannote: use_auth_token → token
PYANNOTE_BASE=${HOME}/venv/lib/python3.12/site-packages/pyannote/audio/core

# pipeline.py
sed -i 's/use_auth_token=use_auth_token/token=use_auth_token/' "$PYANNOTE_BASE/pipeline.py"

# model.py
sed -i 's/use_auth_token=use_auth_token/token=use_auth_token/' "$PYANNOTE_BASE/model.py"
