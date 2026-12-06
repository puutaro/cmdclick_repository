#!/bin/bash

# 必要なシステムパッケージ
sudo apt update && sudo apt install ffmpeg python3-pip python3-venv -y
sudo apt-get install -y \
	pkg-config libavformat-dev libavcodec-dev \
	libavdevice-dev libavutil-dev \
	libavfilter-dev libswscale-dev \
	libswresample-dev

rm -rf ~/venv
# 仮想環境の作成（推奨）
python3 -m venv venv
source venv/bin/activate

# 必要なライブラリのインストール
pip install --upgrade pip
pip uninstall \
	-y \
	faster-whisper opencv-python torch torchaudio torchaudio
# 【重要】音声LLM（Qwen2-Audio / PyTorch / Transformers）に必要なライブラリをインストール
# ※CPU環境で動かす場合のPyTorchと、LLM推論に必要なtransformers, accelerate, librosa等
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
pip install transformers accelerate librosa soundfile opencv-python

pip install faster-whisper opencv-python
pip install "av==12.0.0"

sudo apt-get install \
	-y \
	python3-tk python3-dev portaudio19-dev
pip install pyautogui  pyaudio scipy
pip install --upgrade pillow pyscreeze pyautogui