#!/usr/bin/env bash
set -euo pipefail

ID="${1:-person_001}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_NAME="${ENV_NAME:-talking_gaussian_cu124}"
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate "${ENV_NAME}"
export CUDA_HOME="${CUDA_HOME:-/usr/local/cuda-12.4}"
export LD_LIBRARY_PATH="${CUDA_HOME}/lib64:${LD_LIBRARY_PATH:-}"
export PYTHONNOUSERSITE=1

if [ ! -f "${ROOT_DIR}/data/${ID}/${ID}.mp4" ]; then
  echo "Missing input video: ${ROOT_DIR}/data/${ID}/${ID}.mp4" >&2
  echo "Place or generate a 25 FPS 512x512 video before preprocessing." >&2
  exit 2
fi

mkdir -p "${ROOT_DIR}/third_party/TalkingGaussian/data/${ID}"
cp "${ROOT_DIR}/data/${ID}/${ID}.mp4" "${ROOT_DIR}/third_party/TalkingGaussian/data/${ID}/${ID}.mp4"

cd "${ROOT_DIR}/third_party/TalkingGaussian"
python data_utils/process.py "data/${ID}/${ID}.mp4"
if [ -f "data/${ID}/aud.npy" ] && [ ! -e "data/${ID}/aud_ds.npy" ]; then
  ln -s aud.npy "data/${ID}/aud_ds.npy"
fi

if ! command -v FeatureExtraction >/dev/null 2>&1; then
  echo "OpenFace FeatureExtraction not found. Generate data/${ID}/au.csv before training." >&2
else
  mkdir -p "data/${ID}/openface"
  FeatureExtraction -f "data/${ID}/${ID}.mp4" -out_dir "data/${ID}/openface"
  cp "data/${ID}/openface/${ID}.csv" "data/${ID}/au.csv"
fi

export PYTHONPATH=./data_utils/easyportrait
python ./data_utils/easyportrait/create_teeth_mask.py "./data/${ID}"
