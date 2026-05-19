#!/usr/bin/env bash
set -euo pipefail

ID="${1:-person_001}"
PROJECT="${2:-person_001_tg_baseline}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_NAME="${ENV_NAME:-talking_gaussian_cu124}"
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate "${ENV_NAME}"
export CUDA_HOME="${CUDA_HOME:-/usr/local/cuda-12.4}"
export LD_LIBRARY_PATH="${CUDA_HOME}/lib64:${LD_LIBRARY_PATH:-}"
export PYTHONNOUSERSITE=1
cd "${ROOT_DIR}/third_party/TalkingGaussian"

mkdir -p "${ROOT_DIR}/outputs/logs"
python synthesize_fuse.py -S "data/${ID}" -M "output/${PROJECT}" --eval 2>&1 | tee "${ROOT_DIR}/outputs/logs/${PROJECT}_eval.log"

RENDER_DIR="output/${PROJECT}/test/ours_None/renders"
if [ -d "${RENDER_DIR}" ]; then
  mkdir -p "${ROOT_DIR}/outputs/${PROJECT}"
  cp -r "output/${PROJECT}/test" "${ROOT_DIR}/outputs/${PROJECT}/"
  FIRST_PNG="$(find "${RENDER_DIR}" -maxdepth 1 -name '*.png' | sort | head -n 1)"
  if [ -n "${FIRST_PNG}" ]; then
    ffmpeg -y -framerate 25 -pattern_type glob -i "${RENDER_DIR}/*.png" -c:v libx264 -pix_fmt yuv420p "${ROOT_DIR}/outputs/baseline_render.mp4"
  fi
fi
