#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "${ROOT_DIR}/third_party" "${ROOT_DIR}/reports"
cd "${ROOT_DIR}/third_party"

if [ ! -d TalkingGaussian ]; then
  git clone https://github.com/Fictionarry/TalkingGaussian.git --recursive
fi

cd TalkingGaussian
git submodule update --init --recursive

git rev-parse HEAD | tee "${ROOT_DIR}/reports/talkinggaussian_commit.txt"
git submodule status | tee "${ROOT_DIR}/reports/talkinggaussian_submodules.txt"
