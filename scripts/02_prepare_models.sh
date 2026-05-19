#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_NAME="${ENV_NAME:-talking_gaussian_cu124}"
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate "${ENV_NAME}"
cd "${ROOT_DIR}/third_party/TalkingGaussian"

bash scripts/prepare.sh

echo "Manual step required:"
echo "1. Download Basel Face Model 2009 from the official site."
echo "2. Copy 01_MorphableModel.mat to:"
echo "   ${ROOT_DIR}/third_party/TalkingGaussian/data_utils/face_tracking/3DMM/01_MorphableModel.mat"
echo "3. Run:"
echo "   cd ${ROOT_DIR}/third_party/TalkingGaussian/data_utils/face_tracking && python convert_BFM.py"

cd data_utils/easyportrait
wget -nc "https://rndml-team-cv.obs.ru-moscow-1.hc.sbercloud.ru/datasets/easyportrait/experiments/models/fpn-fp-512.pth" -O fpn-fp-512.pth
