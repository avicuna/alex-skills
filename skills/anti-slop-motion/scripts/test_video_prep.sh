#!/usr/bin/env bash
# End-to-end smoke test for scripts/video-prep.sh using synthetic ffmpeg media.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PREP="$SCRIPT_DIR/video-prep.sh"

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

# Generate a synthetic 2-second 24fps 1280x720 MP4 + 2-second sine wave audio
ffmpeg -v error -y -f lavfi -i testsrc2=duration=2:size=1280x720:rate=24 \
  -c:v libx264 -pix_fmt yuv420p -g 48 "$TMPDIR/src.mp4"
ffmpeg -v error -y -f lavfi -i sine=frequency=440:duration=2 \
  -ar 48000 -ac 2 "$TMPDIR/tone.wav"

echo "[1/6] probe"
probe_out="$("$PREP" probe "$TMPDIR/src.mp4")"
echo "$probe_out" | grep -q "r_frame_rate=24/1"
echo "$probe_out" | grep -q "keyframes=1"

echo "[2/6] contact-sheet"
"$PREP" contact-sheet "$TMPDIR/src.mp4" "$TMPDIR/sheet.png" 2 2
[ -s "$TMPDIR/sheet.png" ]

echo "[3/6] bounds"
"$PREP" bounds "$TMPDIR/src.mp4" "$TMPDIR/clip"
[ -s "$TMPDIR/clip-first.png" ]
[ -s "$TMPDIR/clip-last.png" ]

echo "[4/6] scrub-desktop + poster"
"$PREP" scrub-desktop "$TMPDIR/src.mp4" "$TMPDIR/desktop.mp4"
desktop_probe="$("$PREP" probe "$TMPDIR/desktop.mp4")"
# 48 frames at -g 8 -> 6 keyframes
echo "$desktop_probe" | grep -q "keyframes=6"
"$PREP" poster "$TMPDIR/desktop.mp4" "$TMPDIR/poster.png"
[ -s "$TMPDIR/poster.png" ]

echo "[5/6] scrub-mobile"
"$PREP" scrub-mobile "$TMPDIR/src.mp4" "$TMPDIR/mobile.mp4"
mobile_probe="$("$PREP" probe "$TMPDIR/mobile.mp4")"
# 48 frames at -g 4 -> 12 keyframes
echo "$mobile_probe" | grep -q "keyframes=12"

echo "[6/6] loudnorm"
"$PREP" loudnorm "$TMPDIR/desktop.mp4" "$TMPDIR/tone.wav" "$TMPDIR/final.mp4"
audio_codec="$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$TMPDIR/final.mp4")"
[ "$audio_codec" = "aac" ]

echo "ALL 6 CHECKS PASSED"
