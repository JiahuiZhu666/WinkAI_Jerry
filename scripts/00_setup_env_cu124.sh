#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_NAME="${ENV_NAME:-talking_gaussian_cu124}"
CUDA_ROOT="${CUDA_ROOT:-/usr/local/cuda-12.4}"

source "$(conda info --base)/etc/profile.d/conda.sh"

if ! conda env list | awk '{print $1}' | grep -qx "${ENV_NAME}"; then
  conda create -n "${ENV_NAME}" python=3.10 -y
else
  echo "conda env ${ENV_NAME} already exists"
fi

conda activate "${ENV_NAME}"

conda install -y -c pytorch -c nvidia \
  pytorch==2.4.1 torchvision==0.19.1 torchaudio==2.4.1 pytorch-cuda=12.4

# PyTorch 2.4.1 from conda currently fails to import with MKL 2025 on this machine.
conda install -y mkl=2023.1.0

conda install -y \
  numpy=1.26 scipy pandas matplotlib scikit-learn scikit-image pillow tensorboard \
  cmake ninja ffmpeg portaudio pyaudio

cd "${ROOT_DIR}/third_party/TalkingGaussian"

# CUDA 12.4 + PyTorch 2.4 requires C++17. Also force nvcc to use g++, because
# this machine's gcc wrapper does not resolve cc1plus correctly under nvcc.
python - <<'PY'
from pathlib import Path

replacements = {
    "submodules/diff-gaussian-rasterization/setup.py": [
        (
            'extra_compile_args={"nvcc": ["-I" + os.path.join(os.path.dirname(os.path.abspath(__file__)), "third_party/glm/")]}',
            'extra_compile_args={"nvcc": ["-I" + os.path.join(os.path.dirname(os.path.abspath(__file__)), "third_party/glm/"), "-ccbin=/usr/bin/g++"]}',
        ),
    ],
    "submodules/simple-knn/setup.py": [
        (
            'extra_compile_args={"nvcc": [], "cxx": cxx_compiler_flags}',
            'extra_compile_args={"nvcc": ["-ccbin=/usr/bin/g++"], "cxx": cxx_compiler_flags}',
        ),
    ],
    "gridencoder/setup.py": [
        ("'-O3', '-std=c++14',", "'-O3', '-std=c++17',\n    '-ccbin=/usr/bin/g++',"),
        ("c_flags = ['-O3', '-std=c++14']", "c_flags = ['-O3', '-std=c++17']"),
    ],
}

for rel, edits in replacements.items():
    path = Path(rel)
    text = path.read_text()
    for old, new in edits:
        if old in text:
            text = text.replace(old, new)
    path.write_text(text)
PY

export CUDA_HOME="${CUDA_ROOT}"
export PATH="${CUDA_HOME}/bin:${PATH}"
export LD_LIBRARY_PATH="${CUDA_HOME}/lib64:${LD_LIBRARY_PATH:-}"
export MAX_JOBS="${MAX_JOBS:-4}"
export TORCH_CUDA_ARCH_LIST="${TORCH_CUDA_ARCH_LIST:-8.9}"

python -m pip install --no-build-isolation --no-cache-dir \
  ./submodules/diff-gaussian-rasterization ./submodules/simple-knn ./gridencoder

python -m pip install \
  lpips tensorboardX face_alignment python_speech_features numba resampy soundfile \
  configargparse gdown openmim tqdm plyfile imageio-ffmpeg rich packaging PyMCubes==0.1.4

python -m pip install numpy==1.26.4 opencv-python==4.10.0.84

PYTHONNOUSERSITE=1 python - <<'PY'
import importlib
import numpy as np
import torch

print("numpy:", np.__version__)
print("torch:", torch.__version__)
print("torch cuda:", torch.version.cuda)
print("cuda available:", torch.cuda.is_available())

mods = [
    "cv2",
    "diff_gaussian_rasterization",
    "simple_knn._C",
    "gridencoder",
    "lpips",
    "face_alignment",
    "python_speech_features",
    "mcubes",
    "soundfile",
    "configargparse",
    "plyfile",
    "imageio_ffmpeg",
]
for name in mods:
    importlib.import_module(name)
    print("ok:", name)
PY
