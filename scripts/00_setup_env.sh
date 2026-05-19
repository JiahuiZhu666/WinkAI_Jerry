#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT_DIR}/third_party/TalkingGaussian"

if ! conda env list | awk '{print $1}' | grep -qx talking_gaussian; then
  conda env create --file environment.yml
else
  echo "conda env talking_gaussian already exists"
fi

source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate talking_gaussian

pip install "git+https://github.com/facebookresearch/pytorch3d.git"
pip install tensorflow-gpu==2.8.0
pip install -U openmim
mim install mmcv-full==1.7.1
pip install gdown opencv-python imageio imageio-ffmpeg tqdm pandas numpy scipy scikit-image lpips tensorboard

python - <<'PY'
import torch
print('torch:', torch.__version__)
print('cuda available:', torch.cuda.is_available())
print('cuda:', torch.version.cuda)
print('gpu:', torch.cuda.get_device_name(0) if torch.cuda.is_available() else None)
PY
