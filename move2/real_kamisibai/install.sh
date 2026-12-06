#!/bin/bash

# 必要なシステムパッケージ
sudo apt update \
&& sudo apt install \
	-y \
	ffmpeg \
	python3-pip \
	python3-venv \
	portaudio19-dev \
	python3-tk \
	python3-dev \
	scrot \
	gawk \
	libjpeg-dev \
	zlib1g-dev \
	libasound2-dev \
	portaudio19-dev

curl https://raw.githubusercontent.com/puutaro/aku/refs/heads/master/install.sh \
| sudo bash




# 仮想環境の作成（推奨）
python3 -m venv venv
source venv/bin/activate

# 必要なライブラリのインストール
pip install \
	faster-whisper \
	opencv-python \
	pyautogui \
	numpy \
	PyAudio \
	pyaudio \
	scipy \
	Pillow \
	pyscreeze
