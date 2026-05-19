# TalkingGaussian Baseline Runbook

Working directory:

```bash
cd /home/jerry/Desktop/digitalhuman/tgpp_reproduce
```

## Current Status

- Official TalkingGaussian has been cloned to `third_party/TalkingGaussian`.
- Commit: `9bd34f732e30cd94c0a9a087a125d2dda228e258`.
- CUDA 12.4 adaptation env has been created as `talking_gaussian_cu124`.
- PyTorch import check passes with `torch==2.4.1`, `torch.version.cuda==12.4`.
- Core CUDA extensions compile and import: `diff_gaussian_rasterization`, `simple_knn._C`, `gridencoder`.
- Current machine state still blocks GPU training: `nvidia-smi` cannot communicate with the NVIDIA driver, so `torch.cuda.is_available()` is false.
- Basel Face Model 2009 must be downloaded manually because it is license gated.
- OpenFace `FeatureExtraction` is required to produce `au.csv`.

## Commands

```bash
bash scripts/01_download_code.sh
bash scripts/00_setup_env_cu124.sh
bash scripts/02_prepare_models.sh
```

Prepare a normalized 25 FPS, 512x512 video:

```bash
mkdir -p data/person_001
ffmpeg -y -i data/raw_videos/person_001.mp4 \
  -vf "fps=25,scale=512:512:force_original_aspect_ratio=increase,crop=512:512" \
  -r 25 -c:v libx264 -pix_fmt yuv420p \
  data/person_001/person_001.mp4

ffmpeg -y -i data/person_001/person_001.mp4 \
  -ar 16000 -ac 1 data/person_001/audio.wav
```

After BFM and OpenFace are ready:

```bash
bash scripts/04_preprocess_video.sh person_001
cd third_party/TalkingGaussian
conda activate talking_gaussian_cu124
python data_utils/deepspeech_features/extract_ds_features.py --input data/person_001/audio.wav
cd ../..
bash scripts/05_train_baseline.sh person_001 person_001_tg_baseline 0
bash scripts/06_eval_baseline.sh person_001 person_001_tg_baseline
bash scripts/07_export_asset.sh person_001 person_001_tg_baseline
python preprocess/validate_dataset_format.py --person_dir data/person_001 --out reports/person_001_dataset_validation.md
python preprocess/visualize_dataset.py --person_dir data/person_001 --out outputs/region_mask_visualization.mp4
python eval/make_ab_video.py --left data/person_001/person_001.mp4 --right outputs/baseline_render.mp4 --out outputs/baseline_ab_video.mp4
```
