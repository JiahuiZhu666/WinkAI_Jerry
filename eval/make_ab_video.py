#!/usr/bin/env python
import argparse
from pathlib import Path

import cv2
import numpy as np


def open_video(path):
    cap = cv2.VideoCapture(str(path))
    if not cap.isOpened():
        raise SystemExit(f"Cannot open video: {path}")
    return cap


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--left", required=True)
    parser.add_argument("--right", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--fps", type=float, default=25)
    args = parser.parse_args()

    left = open_video(args.left)
    right = open_video(args.right)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)

    ok_l, frame_l = left.read()
    ok_r, frame_r = right.read()
    if not ok_l or not ok_r:
        raise SystemExit("One of the input videos has no frames")

    h = min(frame_l.shape[0], frame_r.shape[0])
    w_l = int(frame_l.shape[1] * h / frame_l.shape[0])
    w_r = int(frame_r.shape[1] * h / frame_r.shape[0])
    writer = cv2.VideoWriter(str(out), cv2.VideoWriter_fourcc(*"mp4v"), args.fps, (w_l + w_r, h))

    idx = 0
    while ok_l and ok_r:
        l = cv2.resize(frame_l, (w_l, h))
        r = cv2.resize(frame_r, (w_r, h))
        canvas = np.concatenate([l, r], axis=1)
        cv2.putText(canvas, "original", (12, 28), cv2.FONT_HERSHEY_SIMPLEX, 0.8, (255, 255, 255), 2)
        cv2.putText(canvas, "TalkingGaussian", (w_l + 12, 28), cv2.FONT_HERSHEY_SIMPLEX, 0.8, (255, 255, 255), 2)
        cv2.putText(canvas, f"{idx:05d}", (12, h - 16), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (255, 255, 255), 2)
        writer.write(canvas)
        idx += 1
        ok_l, frame_l = left.read()
        ok_r, frame_r = right.read()

    writer.release()
    left.release()
    right.release()
    print(out)


if __name__ == "__main__":
    main()
