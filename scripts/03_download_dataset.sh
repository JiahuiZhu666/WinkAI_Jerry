#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "${ROOT_DIR}/data/official_samples" "${ROOT_DIR}/data/raw_videos"

echo "Official sample videos are in the Google Drive folder linked from TalkingGaussian README:"
echo "https://drive.google.com/drive/folders/1E_8W805lioIznqbkvTQHWWi5IFXUG7Er"
echo "Put videos under: ${ROOT_DIR}/data/official_samples/<ID>/<ID>.mp4"
echo "Internal video path expected by this baseline: ${ROOT_DIR}/data/raw_videos/person_001.mp4"
