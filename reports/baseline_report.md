# TalkingGaussian Baseline Reproduction Report

## 1. Environment
- OS: Ubuntu/Linux, exact version pending.
- GPU: blocked, `nvidia-smi` failed to communicate with NVIDIA driver on 2026-05-18.
- CUDA: CUDA 12.4 adaptation environment created; runtime check still blocked by driver.
- PyTorch: `2.4.1` with `torch.version.cuda == 12.4` in `talking_gaussian_cu124`.
- Python: `3.10.20` in `talking_gaussian_cu124`.
- TalkingGaussian commit: `9bd34f732e30cd94c0a9a087a125d2dda228e258`.
- Submodule status: saved in `reports/talkinggaussian_submodules.txt`.
- RAM: 62 GiB total, 57 GiB available at initial check.
- Disk: `/home/jerry` has 121 GiB available at initial check.

## 2. Dataset
- ID: `person_001`.
- Source: pending. Expected input path is `data/raw_videos/person_001.mp4`.
- FPS: target 25.
- Resolution: target 512x512.
- Duration: pending.
- Frame count: pending.
- Audio sample rate: target 16000 Hz mono.
- Notes: no official/internal dataset has been staged yet in this project directory.

## 3. Preprocessing
- `process.py` status: pending data, BFM 2009 model, and environment.
- OpenFace AU status: pending `FeatureExtraction`; do not train without `data/person_001/au.csv`.
- Teeth mask status: pending EasyPortrait dependency and weight.
- Tracking overlay path: `outputs/tracking_overlay.mp4`, pending.
- Region mask visualization path: `outputs/region_mask_visualization.mp4`, pending.

## 4. Training
- Command: `bash scripts/05_train_baseline.sh person_001 person_001_tg_baseline 0`.
- Start time: pending.
- End time: pending.
- Total time: pending.
- Peak GPU memory: pending.
- Output path: `third_party/TalkingGaussian/output/person_001_tg_baseline`.
- Checkpoint path: pending successful training.
- Current blocker: NVIDIA driver/GPU unavailable.

## 5. Rendering / Evaluation
- Eval command: `bash scripts/06_eval_baseline.sh person_001 person_001_tg_baseline`.
- Render output: pending training.
- FPS: target 25.
- Baseline video: `outputs/baseline_render.mp4`, pending.
- A/B video: `outputs/baseline_ab_video.mp4`, pending.

## 6. Observed Quality
- identity consistency: pending.
- mouth quality: pending.
- teeth quality: pending.
- eye quality: pending.
- hair / neck stability: pending.
- flicker: pending.
- failure cases: pending.

## 7. Problems and Fixes
- dependency problems: official CUDA 11.3 environment failed on this CUDA 12.4 machine; CUDA 12.4 adaptation env was created instead. Local CUDA extensions compile and import after forcing C++17 and `/usr/bin/g++` as nvcc host compiler.
- data problems: input `person_001` video not staged.
- tracking problems: BFM 2009 requires manual licensed download.
- training problems: current NVIDIA driver state blocks CUDA training.
- rendering problems: pending training.

## 8. Deliverables
- [x] `reports/baseline_report.md`
- [ ] `outputs/baseline_render.mp4`
- [ ] `outputs/baseline_ab_video.mp4`
- [ ] `outputs/tracking_overlay.mp4`
- [ ] `outputs/region_mask_visualization.mp4`
- [x] `configs/tg_baseline.yaml`
- [x] `README_run_baseline.md`
- [x] runtime asset bundle skeleton

## 9. Next Step
- Ready for Algorithm B: No.
- Missing items: working NVIDIA driver, conda environment, BFM 2009, OpenFace AU extraction, staged training video, preprocessing, training, evaluation, and final Gaussian asset export.
