#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${1:-https://github.com/JiahuiZhu666/WinkAI_Jerry.git}"
COMMIT_MSG="${2:-Add TalkingGaussian CUDA 12.4 reproduction code}"

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASE_DIR="$(cd "${SRC_DIR}/.." && pwd)"
UPLOAD_DIR="${BASE_DIR}/WinkAI_Jerry_upload"

mkdir -p "${UPLOAD_DIR}"

rsync -av --delete "${SRC_DIR}/" "${UPLOAD_DIR}/" \
  --exclude '.git/' \
  --exclude '__pycache__/' \
  --exclude '*.pyc' \
  --exclude 'data/' \
  --exclude 'outputs/' \
  --exclude 'third_party/TalkingGaussian/data/' \
  --exclude 'third_party/TalkingGaussian/output/' \
  --exclude 'third_party/OpenFace/' \
  --exclude '*.pth' \
  --exclude '*.pt' \
  --exclude '*.ckpt' \
  --exclude '*.onnx' \
  --exclude '*.npy' \
  --exclude '*.npz' \
  --exclude '*.mat' \
  --exclude '*.mp4' \
  --exclude '*.mov' \
  --exclude '*.avi' \
  --exclude '*.wav' \
  --exclude '*.jpg' \
  --exclude '*.jpeg' \
  --exclude '*.png'

cat > "${UPLOAD_DIR}/.gitignore" <<'EOF'
__pycache__/
*.pyc

data/
outputs/
third_party/TalkingGaussian/data/
third_party/TalkingGaussian/output/
third_party/OpenFace/

*.pth
*.pt
*.ckpt
*.onnx
*.npy
*.npz
*.mat

*.mp4
*.mov
*.avi
*.wav
*.jpg
*.jpeg
*.png
EOF

cd "${UPLOAD_DIR}"

echo "Checking files larger than 50MB..."
if find . -type f -size +50M -print | grep -q .; then
  echo "Found files larger than 50MB. Refusing to push:"
  find . -type f -size +50M -print
  exit 3
fi

if [ ! -d .git ]; then
  git init
fi

git branch -M main

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "${REPO_URL}"
else
  git remote add origin "${REPO_URL}"
fi

git add .

if git diff --cached --quiet; then
  echo "No changes to commit."
else
  git commit -m "${COMMIT_MSG}"
fi

git push -u origin main

echo "Uploaded code to: ${REPO_URL}"
echo "Upload directory: ${UPLOAD_DIR}"
