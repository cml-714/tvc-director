#!/usr/bin/env bash
set -euo pipefail

INPUT_IMAGE="${1:-ad-shortfilm/assets/ad-milk.jpg}"
OUTPUT_VIDEO="${2:-ad-shortfilm/output/ad-calcium-shortfilm-v1.mp4}"

mkdir -p "$(dirname "$OUTPUT_VIDEO")"

ffmpeg -y \
  -loop 1 -i "$INPUT_IMAGE" \
  -f lavfi -i "sine=frequency=392:sample_rate=48000:duration=10" \
  -f lavfi -i "sine=frequency=523.25:sample_rate=48000:duration=10" \
  -filter_complex "
[0:v]scale=1240:2200:force_original_aspect_ratio=increase,crop=1240:2200,boxblur=30:2[bg];
[0:v]scale=760:-1[fg];
[bg][fg]overlay=x='(W-w)/2+12*sin(1.3*t)':y='(H-h)/2-80+16*sin(1.8*t)':eval=frame[comp];
[comp]crop=1080:1920:x='80+20*sin(0.5*t)':y='140+18*cos(0.4*t)',
eq=saturation=1.12:contrast=1.06:brightness=0.02,
drawbox=x=0:y=0:w=iw:h=180:color=0x00BCD4@0.18:t=fill,
drawbox=x=0:y=1680:w=iw:h=240:color=black@0.26:t=fill,
drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:text='AD Calcium Milk':fontcolor=white:fontsize=72:x='(w-text_w)/2':y=1700,
drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf:text='Fresh and nostalgic vibe':fontcolor=0xC9F6FF:fontsize=44:x='(w-text_w)/2':y=1788[v];
[1:a][2:a]amix=inputs=2:weights='0.6 0.4',volume=0.08,afade=t=in:st=0:d=1.2,afade=t=out:st=8.6:d=1.4[a]
" \
  -map "[v]" -map "[a]" \
  -t 10 -r 30 \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
  -c:a aac -b:a 160k \
  "$OUTPUT_VIDEO"

echo "Rendered: $OUTPUT_VIDEO"
