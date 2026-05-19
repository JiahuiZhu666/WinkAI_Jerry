#!/usr/bin/env python
import argparse
import json
from pathlib import Path

import cv2
import numpy as np


def load_landmarks(path):
    if not path.exists():
        return {}
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def landmarks_for_frame(data, idx):
    key = str(idx)
    value = data.get(key) or data.get(f"{idx:05d}") or data.get("frames", {}).get(key)
    if isinstance(value, dict):
        value = value.get("landmarks") or value.get("points")
    if value is None:
        return np.empty((0, 2), dtype=np.float32)
    arr = np.asarray(value, dtype=np.float32)
    if arr.ndim == 3:
        arr = arr[0]
    return arr[:, :2] if arr.size else np.empty((0, 2), dtype=np.float32)


def draw_axes(frame):
    h, w = frame.shape[:2]
    origin = (w - 80, 80)
    cv2.arrowedLine(frame, origin, (origin[0] + 45, origin[1]), (0, 0, 255), 2)
    cv2.arrowedLine(frame, origin, (origin[0], origin[1] - 45), (0, 255, 0), 2)
    cv2.arrowedLine(frame, origin, (origin[0] - 30, origin[1] + 30), (255, 0, 0), 2)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--person_dir", required=True)
    parser.add_argument("--out", default="outputs/tracking_overlay.mp4")
    args = parser.parse_args()

    person_dir = Path(args.person_dir)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)

    frames = sorted((person_dir / "frames").glob("*.png")) or sorted((person_dir / "ori_imgs").glob("*.png"))
    if not frames:
        raise SystemExit(f"No frames found under {person_dir}/frames or {person_dir}/ori_imgs")

    landmarks = load_landmarks(person_dir / "landmarks" / "face_2d.json")
    first = cv2.imread(str(frames[0]))
    writer = cv2.VideoWriter(str(out), cv2.VideoWriter_fourcc(*"mp4v"), 25, (first.shape[1], first.shape[0]))

    for idx, frame_path in enumerate(frames):
        frame = cv2.imread(str(frame_path))
        if frame is None:
            continue
        pts = landmarks_for_frame(landmarks, idx)
        for x, y in pts:
            cv2.circle(frame, (int(x), int(y)), 1, (0, 255, 255), -1)
        draw_axes(frame)
        cv2.putText(frame, f"{idx:05d}", (12, 28), cv2.FONT_HERSHEY_SIMPLEX, 0.8, (255, 255, 255), 2)
        writer.write(frame)

    writer.release()
    print(out)


if __name__ == "__main__":
    main()
