#!/usr/bin/env bash
set -euo pipefail

ID="${1:-person_001}"
PROJECT="${2:-person_001_tg_baseline_v2}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TG_DIR="${ROOT_DIR}/third_party/TalkingGaussian"

cd "${TG_DIR}"

RENDER="output/${PROJECT}/test/ours_None/renders/out.mp4"
GT="output/${PROJECT}/test/ours_None/gt/out.mp4"
AUDIO="data/${ID}/person_001.mp4"
OUT_DIR="output/${PROJECT}/test/ours_None/compare"
OUT="${OUT_DIR}/gt_vs_render_with_audio.mp4"

if [ ! -f "${RENDER}" ]; then
  echo "Missing render video: ${TG_DIR}/${RENDER}" >&2
  exit 2
fi

if [ ! -f "${GT}" ]; then
  echo "Missing GT video: ${TG_DIR}/${GT}" >&2
  exit 2
fi

if [ ! -f "${AUDIO}" ]; then
  echo "Missing audio source video: ${TG_DIR}/${AUDIO}" >&2
  exit 2
fi

mkdir -p "${OUT_DIR}"

ffmpeg -y \
  -i "${GT}" \
  -i "${RENDER}" \
  -i "${AUDIO}" \
  -filter_complex "\
    [0:v]scale=512:512,setsar=1[v0];\
    [1:v]scale=512:512,setsar=1[v1];\
    [v0][v1]hstack=inputs=2[v]" \
  -map "[v]" \
  -map 2:a:0 \
  -c:v libx264 \
  -pix_fmt yuv420p \
  -c:a aac \
  -shortest \
  "${OUT}"

echo "Wrote: ${TG_DIR}/${OUT}"
