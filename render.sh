#!/bin/zsh
# Render the complete shot directly from source. Only the picture is encoded.
set -eu
set -o pipefail
cd -- "$(dirname "$0")"
case "${1:-preview}" in
  preview) width=960; height=504; samples=1; preset=fast; crf=16; name=preview ;;
  full)    width=2048; height=1076; samples=16; preset=slow; crf=14; name=full ;;
  *) print -u2 '用法：zsh render.sh preview 或 zsh render.sh full'; exit 1 ;;
esac
for tool in clang++ ffmpeg ffprobe; do
  if ! command -v "$tool" >/dev/null; then
    print -u2 "未找到 $tool，请先检查 README.md 中的运行环境。"
    exit 1
  fi
done
if ! ffmpeg -hide_banner -encoders 2>/dev/null | grep -w libx264 >/dev/null; then
  print -u2 "请使用带 libx264 编码器的 FFmpeg。"
  exit 1
fi
mkdir -p output
dest="$PWD/output/${name}_$(date +%Y%m%d_%H%M%S).mp4"
cd src
clang++ -O3 -std=c++17 -fobjc-arc -framework Foundation -framework Metal main.mm -o ../output/render
../output/render "$width" "$height" "$samples" --range 73 1696 1 | \
  ffmpeg -nostdin -hide_banner -loglevel error -n -f rawvideo -pix_fmt rgba -s "${width}x${height}" -framerate 24 -i - \
    -an -vf 'scale=out_color_matrix=bt709:out_range=tv:flags=lanczos+accurate_rnd,format=yuv420p,setparams=range=tv:color_primaries=bt709:color_trc=bt709:colorspace=bt709' \
    -c:v libx264 -threads 6 -preset "$preset" -crf "$crf" -g 48 -x264-params 'colorprim=bt709:transfer=bt709:colormatrix=bt709' \
    -colorspace bt709 -color_primaries bt709 -color_trc bt709 -movflags +faststart+write_colr "$dest"
frames=$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$dest")
[[ "$frames" == 1696 ]] || { print -u2 "输出不完整，收到 $frames 帧。"; exit 1; }
print "已生成 1696 帧无声画面，文件在 $dest"
