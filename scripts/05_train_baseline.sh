#!/usr/bin/env bash
set -euo pipefail

ID="${1:-person_001}"
PROJECT="${2:-person_001_tg_baseline}"
GPU_ID="${3:-0}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_NAME="${ENV_NAME:-talking_gaussian_cu124}"
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate "${ENV_NAME}"
export CUDA_HOME="${CUDA_HOME:-/usr/local/cuda-12.4}"
export LD_LIBRARY_PATH="${CUDA_HOME}/lib64:${LD_LIBRARY_PATH:-}"
export PYTHONNOUSERSITE=1
cd "${ROOT_DIR}/third_party/TalkingGaussian"

mkdir -p "${ROOT_DIR}/outputs/logs"

if ! command -v nvidia-smi >/dev/null 2>&1 || ! nvidia-smi >/dev/null 2>&1; then
  echo "NVIDIA driver/GPU is unavailable; training cannot start on this machine state." >&2
  exit 3
fi

START_TIME="$(date -Is)"
echo "training_start=${START_TIME}" | tee "${ROOT_DIR}/outputs/logs/${PROJECT}_train_meta.log"
nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader | tee -a "${ROOT_DIR}/outputs/logs/${PROJECT}_train_meta.log"

if [ -f scripts/train_xx.sh ]; then
  bash scripts/train_xx.sh "data/${ID}" "output/${PROJECT}" "${GPU_ID}" 2>&1 | tee "${ROOT_DIR}/outputs/logs/${PROJECT}_train.log"
else
  CUDA_VISIBLE_DEVICES="${GPU_ID}" python train_face.py -S "data/${ID}" -M "output/${PROJECT}" 2>&1 | tee "${ROOT_DIR}/outputs/logs/${PROJECT}_train_face.log"
  CUDA_VISIBLE_DEVICES="${GPU_ID}" python train_mouth.py -S "data/${ID}" -M "output/${PROJECT}" 2>&1 | tee "${ROOT_DIR}/outputs/logs/${PROJECT}_train_mouth.log"
  CUDA_VISIBLE_DEVICES="${GPU_ID}" python train_fuse.py -S "data/${ID}" -M "output/${PROJECT}" 2>&1 | tee "${ROOT_DIR}/outputs/logs/${PROJECT}_train_fuse.log"
fi

echo "training_end=$(date -Is)" | tee -a "${ROOT_DIR}/outputs/logs/${PROJECT}_train_meta.log"
