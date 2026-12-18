#!/usr/bin/env bash
# Deterministic video preparation, inspection, and QA helper for anti-slop motion workflows.
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
Usage:
  video-prep.sh probe <input.mp4>
  video-prep.sh contact-sheet <input.mp4> <output.png> [fps=1] [cols=4]
  video-prep.sh bounds <input.mp4> <output-prefix>
  video-prep.sh poster <input.mp4> <output.png>
  video-prep.sh scrub-desktop <input.mp4> <output.mp4>
  video-prep.sh scrub-mobile <input.mp4> <output.mp4>
  video-prep.sh loudnorm <video.mp4> <audio-file> <output.mp4>
EOF
  exit 2
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 127
  }
}

require_file() {
  [ -f "$1" ] || {
    echo "Input file not found: $1" >&2
    exit 2
  }
}

ensure_parent() {
  mkdir -p "$(dirname "$1")"
}

[ "$#" -ge 2 ] || usage
require_cmd ffmpeg
require_cmd ffprobe

action="$1"
shift

case "$action" in
  probe)
    [ "$#" -eq 1 ] || usage
    input="$1"
    require_file "$input"

    stream_info="$(ffprobe -v error -select_streams v:0 \
      -show_entries stream=codec_name,width,height,r_frame_rate,avg_frame_rate,pix_fmt \
      -of default=noprint_wrappers=1 "$input")"
    duration="$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$input")"
    size_bytes="$(wc -c < "$input" | tr -d ' ')"

    keyframe_stats="$(ffprobe -v error -select_streams v:0 -skip_frame nokey \
      -show_entries frame=pts_time -of csv=p=0 "$input" | awk '
        NF && $1 != "N/A" {
          n++
          t = $1 + 0
          if (n > 1) {
            gap = t - prev
            if (gap > max_gap) max_gap = gap
          }
          prev = t
        }
        END {
          printf "keyframes=%d\nmax_keyframe_gap_s=%.3f\n", n + 0, max_gap + 0
        }
      ')"

    echo "$stream_info"
    echo "duration_s=${duration:-0}"
    echo "size_bytes=${size_bytes}"
    echo "$keyframe_stats"
    ;;

  contact-sheet)
    [ "$#" -ge 2 ] && [ "$#" -le 4 ] || usage
    input="$1"
    output="$2"
    fps="${3:-1}"
    cols="${4:-4}"
    require_file "$input"
    ensure_parent "$output"

    duration="$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$input")"
    rows="$(awk -v d="${duration:-1}" -v f="$fps" -v c="$cols" '
      BEGIN {
        frames = int(d * f + 0.999)
        if (frames < 1) frames = 1
        r = int((frames + c - 1) / c)
        if (r < 1) r = 1
        print r
      }
    ')"

    # Tile sampled frames into a compact grid so an agent can review pacing in one image.
    ffmpeg -v error -y -i "$input" \
      -vf "fps=${fps},scale=480:-2,tile=${cols}x${rows}:padding=4:margin=4:color=black" \
      -frames:v 1 -q:v 2 "$output"
    ;;

  bounds)
    [ "$#" -eq 2 ] || usage
    input="$1"
    prefix="$2"
    require_file "$input"
    ensure_parent "${prefix}-first.png"

    ffmpeg -v error -y -ss 0 -i "$input" -frames:v 1 -q:v 2 "${prefix}-first.png"
    # Reversing short clips guarantees the exact final decoded frame rather than a timestamp guess.
    ffmpeg -v error -y -i "$input" -vf reverse -frames:v 1 -q:v 2 "${prefix}-last.png"
    ;;

  poster)
    [ "$#" -eq 2 ] || usage
    input="$1"
    output="$2"
    require_file "$input"
    ensure_parent "$output"

    ffmpeg -v error -y -ss 0 -i "$input" -frames:v 1 -q:v 2 "$output"
    ;;

  scrub-desktop)
    [ "$#" -eq 2 ] || usage
    input="$1"
    output="$2"
    require_file "$input"
    ensure_parent "$output"

    ffmpeg -v error -y -i "$input" -an \
      -c:v libx264 -preset slow -crf 20 -pix_fmt yuv420p \
      -g 8 -keyint_min 8 -sc_threshold 0 -movflags +faststart "$output"
    ;;

  scrub-mobile)
    [ "$#" -eq 2 ] || usage
    input="$1"
    output="$2"
    require_file "$input"
    ensure_parent "$output"

    ffmpeg -v error -y -i "$input" -an \
      -vf "scale=-2:'min(720,ih)'" \
      -c:v libx264 -preset slow -crf 23 -pix_fmt yuv420p \
      -g 4 -keyint_min 4 -sc_threshold 0 -movflags +faststart "$output"
    ;;

  loudnorm)
    [ "$#" -eq 3 ] || usage
    video="$1"
    audio="$2"
    output="$3"
    require_file "$video"
    require_file "$audio"
    ensure_parent "$output"

    ffmpeg -v error -y -i "$video" -i "$audio" \
      -map 0:v:0 -map 1:a:0 \
      -c:v copy \
      -af "loudnorm=I=-16:TP=-1.5:LRA=11" \
      -c:a aac -b:a 192k -shortest -movflags +faststart "$output"
    ;;

  *)
    usage
    ;;
esac
