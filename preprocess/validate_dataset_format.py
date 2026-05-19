#!/usr/bin/env python
import argparse
import json
from pathlib import Path

import cv2


def video_info(path):
    cap = cv2.VideoCapture(str(path))
    if not cap.isOpened():
        return None
    fps = cap.get(cv2.CAP_PROP_FPS) or 0
    frames = int(cap.get(cv2.CAP_PROP_FRAME_COUNT) or 0)
    width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH) or 0)
    height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT) or 0)
    cap.release()
    duration = frames / fps if fps else 0
    return {"fps": fps, "frames": frames, "width": width, "height": height, "duration": duration}


def load_meta(path):
    if not path.exists():
        return {}
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def check_timestamps(meta, failures):
    timestamps = meta.get("timestamp_ms") or meta.get("timestamps_ms") or []
    if not timestamps:
        return
    gaps = [b - a for a, b in zip(timestamps, timestamps[1:])]
    if not gaps:
        return
    median = sorted(gaps)[len(gaps) // 2]
    bad = [i for i, gap in enumerate(gaps) if abs(gap - median) > 2]
    if bad:
        failures.append(f"timestamp_ms is not continuous near indices: {bad[:20]}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--person_dir", required=True)
    parser.add_argument("--out", required=True)
    args = parser.parse_args()

    person_dir = Path(args.person_dir)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)

    failures = []
    warnings = []
    lines = [f"# Dataset Validation: {person_dir}", ""]

    video = person_dir / "video.mp4"
    if not video.exists():
        alt = person_dir / f"{person_dir.name}.mp4"
        video = alt if alt.exists() else video
    audio = person_dir / "audio.wav"
    frames_dir = person_dir / "frames"
    meta_path = person_dir / "meta.json"
    meta = load_meta(meta_path)

    for label, path in [("video", video), ("audio", audio)]:
        if path.exists():
            lines.append(f"- {label}: PASS `{path}`")
        else:
            failures.append(f"missing {label}: {path}")
            lines.append(f"- {label}: FAIL `{path}`")

    info = video_info(video) if video.exists() else None
    if info:
        lines.append(f"- fps: {info['fps']:.3f}")
        lines.append(f"- resolution: {info['width']}x{info['height']}")
        lines.append(f"- duration: {info['duration']:.3f}s")
        lines.append(f"- video_frames: {info['frames']}")

    frame_files = sorted(list(frames_dir.glob("*.png")) + list(frames_dir.glob("*.jpg")))
    if frames_dir.exists() and frame_files:
        lines.append(f"- frames: PASS {len(frame_files)} files")
    else:
        failures.append(f"missing frames under {frames_dir}")
        lines.append("- frames: FAIL")

    expected_frames = meta.get("frame_count") or meta.get("num_frames")
    if expected_frames is not None and int(expected_frames) != len(frame_files):
        failures.append(f"frame count mismatch: meta={expected_frames}, files={len(frame_files)}")

    required_dirs = [person_dir / "tracking", person_dir / "masks"]
    for required in required_dirs:
        if required.exists() and any(required.rglob("*")):
            lines.append(f"- {required.name}: PASS")
        else:
            failures.append(f"missing or empty {required}")
            lines.append(f"- {required.name}: FAIL")

    required_tracking = ["camera.json", "head_pose.json", "flame_or_3dmm.json", "expression.json"]
    tracking_dir = person_dir / "tracking"
    for name in required_tracking:
        if not (tracking_dir / name).exists():
            warnings.append(f"missing tracking file: {tracking_dir / name}")

    check_timestamps(meta, failures)

    lines.append("")
    lines.append("## Result")
    lines.append("PASS" if not failures else "FAIL")
    if failures:
        lines.append("")
        lines.append("## Failures")
        lines.extend(f"- {item}" for item in failures)
    if warnings:
        lines.append("")
        lines.append("## Warnings")
        lines.extend(f"- {item}" for item in warnings)

    out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("PASS" if not failures else "FAIL")
    print(out)
    raise SystemExit(1 if failures else 0)


if __name__ == "__main__":
    main()
