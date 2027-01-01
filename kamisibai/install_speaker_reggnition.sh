#!/usr/bin/env bash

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
scriptFileName=install_speaker_reggnition.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

VENV_DIR="${HOME}/venv"
WITH_DIARIZATION=1
WITH_READING=1

for arg in "$@"; do
  case "$arg" in
    --no-diarization) WITH_DIARIZATION=0 ;;
    --no-reading) WITH_READING=0 ;;
    --venv=*) VENV_DIR="${arg#*=}" ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

echo "[1/4] apt パッケージ確認・インストール..."
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  ffmpeg \
  tesseract-ocr \
  tesseract-ocr-jpn \
  tesseract-ocr-eng \
  python3-venv \
  python3-pip

echo "[2/4] venv 作成・更新 (${VENV_DIR})..."
if [ ! -x "${VENV_DIR}/bin/python" ]; then
  python3 -m venv "${VENV_DIR}"
fi
"${VENV_DIR}/bin/python" -m pip install --upgrade pip setuptools wheel

echo "[3/4] ベース・OCR パッケージインストール..."
"${VENV_DIR}/bin/pip" install "numpy>=1.22,<2.6"
"${VENV_DIR}/bin/pip" install --upgrade \
  faster-whisper \
  opencv-python \
  pytesseract \
  pykakasi \
  pillow

if [ "$WITH_READING" -eq 1 ]; then
  echo "[3.5/4] 読み取得 (SudachiPy) インストール..."
  "${VENV_DIR}/bin/pip" install --upgrade \
    sudachipy \
    sudachidict-core
fi

if [ "$WITH_DIARIZATION" -eq 1 ]; then
  echo "[4/4] 話者分離 (ECAPA-TDNN + 階層的クラスタリング) インストール..."
  "${VENV_DIR}/bin/pip" install --upgrade \
    torch \
    torchaudio \
    speechbrain \
    huggingface_hub \
    scipy
fi

echo "[完了] 動作確認..."
"${VENV_DIR}/bin/python" -c "
import cv2, numpy, pytesseract, faster_whisper
print('core: OK')
try:
    import sudachipy, sudachidict_core
    print('sudachi: OK')
except Exception as e:
    print('sudachi: NG ->', e)
try:
    import torch, torchaudio, scipy
    from speechbrain.inference.speaker import EncoderClassifier
    print('diarization: OK')
except Exception as e:
    print('diarization: NG ->', e)
"