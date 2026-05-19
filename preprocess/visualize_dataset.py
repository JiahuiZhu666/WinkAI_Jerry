#!/usr/bin/env python
import argparse
import random
from pathlib import Path

import cv2
import numpy as np


PALETTE = [
    (0, 0, 0), (80, 180, 255), (0, 80, 255), (0, 180, 180),
    (255, 100, 100), (255, 255, 80), (180, 255, 80), (180, 80, 255),
    (80, 255, 180), (255, 80, 180), (120, 160, 80), (80, 120, 160),
    (160, 80, 120), (40, 40, 40),
]


def read_mask(path, shape):
    if path is None:
        return np.zeros(shape[:2], dtype=np.uint8)
    mask = cv2.imread(str(path), cv2.IMREAD_UNCHANGED)
    if mask is None:
        return np.zeros(shape[:2], dtype=np.uint8)
    if mask.ndim == 3:
        mask = mask[:, :, 0]
    if mask.shape[:2] != shape[:2]:
        mask = cv2.resize(mask, (shape[1], shape[0]), interpolation=cv2.INTER_NEAREST)
    return mask.astype(np.uint8)


def colorize(mask):
    out = np.zeros((*mask.shape, 3), dtype=np.uint8)
    for idx, color in enumerate(PALETTE):
        out[mask == idx] = color
    unknown = mask >= len(PALETTE)
    out[unknown] = (255, 255, 255)
    return out


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--person_dir", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--samples_dir", default="reports/region_samples")
    args = parser.parse_args()

    person_dir = Path(args.person_dir)
    out = Path(args.out)
    samples_dir = Path(args.samples_dir)
    out.parent.mkdir(parents=True, exist_ok=True)
    samples_dir.mkdir(parents=True, exist_ok=True)

    frames = sorted((person_dir / "frames").glob("*.png")) or sorted((person_dir / "ori_imgs").glob("*.png"))
    if not frames:
        raise SystemExit(f"No frames found under {person_dir}/frames or {person_dir}/ori_imgs")

    mask_roots = [person_dir / "masks", person_dir / "parsing"]
    mask_files = []
    for frame in frames:
        candidates = []
        for root in mask_roots:
            candidates.extend([root / frame.name, root / f"{frame.stem}.png", root / f"{frame.stem}.jpg"])
        mask_files.append(next((p for p in candidates if p.exists()), None))

    first = cv2.imread(str(frames[0]))
    writer = cv2.VideoWriter(str(out), cv2.VideoWriter_fourcc(*"mp4v"), 25, (first.shape[1], first.shape[0]))
    sample_ids = set(random.sample(range(len(frames)), min(20, len(frames))))

    for idx, frame_path in enumerate(frames):
        frame = cv2.imread(str(frame_path))
        if frame is None:
            continue
        mask = read_mask(mask_files[idx], frame.shape)
        overlay = cv2.addWeighted(frame, 0.65, colorize(mask), 0.35, 0)
        cv2.putText(overlay, f"{idx:05d}", (12, 28), cv2.FONT_HERSHEY_SIMPLEX, 0.8, (255, 255, 255), 2)
        writer.write(overlay)
        if idx in sample_ids:
            cv2.imwrite(str(samples_dir / f"{idx:05d}.png"), overlay)

    writer.release()
    print(out)


if __name__ == "__main__":
    main()
