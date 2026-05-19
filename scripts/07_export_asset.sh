#!/usr/bin/env bash
set -euo pipefail

ID="${1:-person_001}"
PROJECT="${2:-person_001_tg_baseline}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ASSET_DIR="${ROOT_DIR}/assets/${ID}_v1"
mkdir -p "${ASSET_DIR}"

if [ -d "${ROOT_DIR}/third_party/TalkingGaussian/output/${PROJECT}" ]; then
  cp -r "${ROOT_DIR}/third_party/TalkingGaussian/output/${PROJECT}" "${ASSET_DIR}/official_output"
fi
if [ -d "${ROOT_DIR}/third_party/TalkingGaussian/data/${ID}" ]; then
  cp -r "${ROOT_DIR}/third_party/TalkingGaussian/data/${ID}" "${ASSET_DIR}/official_data_snapshot"
fi

PLY="$(find "${ASSET_DIR}/official_output" -name '*.ply' 2>/dev/null | sort | head -n 1 || true)"
if [ -n "${PLY}" ]; then
  cp "${PLY}" "${ASSET_DIR}/canonical_gaussians.ply"
fi

cat > "${ASSET_DIR}/renderer_config.json" <<JSON
{
  "avatar_id": "${ID}",
  "version": "v1",
  "source_project": "${PROJECT}",
  "fps": 25,
  "resolution": [512, 512],
  "renderer": "TalkingGaussian official renderer",
  "entrypoint_eval": "python synthesize_fuse.py -S data/${ID} -M output/${PROJECT} --eval",
  "entrypoint_audio": "python synthesize_fuse.py -S data/${ID} -M output/${PROJECT} --use_train --audio <audio_feature.npy>"
}
JSON

cat > "${ASSET_DIR}/avatar_card.json" <<JSON
{
  "avatar_id": "${ID}",
  "version": "v1",
  "method": "TalkingGaussian baseline",
  "training_video": "data/${ID}/${ID}.mp4",
  "notes": "Baseline asset exported from official TalkingGaussian output. canonical_gaussians.ply is copied from the first discovered official .ply when available."
}
JSON
