#!/usr/bin/env bash
set -euo pipefail

ID="${1:-person_001}"
PROJECT="${2:-person_001_tg_baseline_v2}"
GPU_ID="${3:-0}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_NAME="${ENV_NAME:-talking_gaussian_cu124}"

source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate "${ENV_NAME}"

export CUDA_HOME="${CUDA_HOME:-/usr/local/cuda-12.4}"
export LD_LIBRARY_PATH="${CUDA_HOME}/lib64:${LD_LIBRARY_PATH:-}"
export PYTHONNOUSERSITE=1
export CUDA_VISIBLE_DEVICES="${GPU_ID}"

cd "${ROOT_DIR}/third_party/TalkingGaussian"
mkdir -p "${ROOT_DIR}/outputs/logs"

DATASET="data/${ID}"
WORKSPACE="output/${PROJECT}"
LOG="${ROOT_DIR}/outputs/logs/${PROJECT}_resume_face_fuse_eval.log"

if [ ! -f "${DATASET}/transforms_train.json" ]; then
  echo "Missing dataset: ${DATASET}/transforms_train.json" >&2
  exit 2
fi

if [ ! -f "${WORKSPACE}/chkpnt_mouth_latest.pth" ]; then
  echo "Missing mouth checkpoint: ${WORKSPACE}/chkpnt_mouth_latest.pth" >&2
  exit 2
fi

if [ ! -f "${WORKSPACE}/chkpnt_face_latest.pth" ]; then
  echo "Missing face checkpoint: ${WORKSPACE}/chkpnt_face_latest.pth" >&2
  exit 2
fi

{
  echo "resume_start=$(date -Is)"
  nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader

  if [ ! -f "${WORKSPACE}/point_cloud/iteration_50000_face/point_cloud.ply" ]; then
    python train_face.py \
      -s "${DATASET}" \
      -m "${WORKSPACE}" \
      --init_num 2000 \
      --densify_grad_threshold 0.0005 \
      --audio_extractor deepspeech \
      --start_checkpoint "${WORKSPACE}/chkpnt_face_latest.pth"
  else
    echo "Face stage already has iteration_50000_face; skipping train_face."
  fi

  if [ ! -f "${WORKSPACE}/chkpnt_fuse_latest.pth" ]; then
    python train_fuse.py \
      -s "${DATASET}" \
      -m "${WORKSPACE}" \
      --opacity_lr 0.001 \
      --audio_extractor deepspeech
  else
    echo "Fuse checkpoint exists; skipping train_fuse."
  fi

  python synthesize_fuse.py \
    -s "${DATASET}" \
    -m "${WORKSPACE}" \
    --eval \
    --audio_extractor deepspeech

  python metrics.py \
    "${WORKSPACE}/test/ours_None/renders/out.mp4" \
    "${WORKSPACE}/test/ours_None/gt/out.mp4"

  echo "resume_end=$(date -Is)"
} 2>&1 | tee "${LOG}"
