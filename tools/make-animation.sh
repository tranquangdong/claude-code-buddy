#!/bin/bash
# claude-code-buddy — biến video/GIF của bạn thành animation dùng được (macOS / Linux).
# Cần ffmpeg (macOS: brew install ffmpeg).
#
#   tools/make-animation.sh <video-hoặc-gif> <tên> [tuỳ chọn]
#     --fps 20               số khung/giây (mặc định 20)
#     --width 360            chiều ngang khung (mặc định 360)
#     --chroma 00FF00        xoá nền màu (phông xanh): mã màu hex
#     --similarity 0.25      độ "rộng" khi xoá nền màu (0.01–1)
#     --rembg                tách nền tự động bằng AI (cần: pip install "rembg[cpu,cli]")
#     --use working|done     đặt luôn làm animation "đang làm" hoặc "xong việc"
#     --out <thư-mục>        nơi lưu (mặc định ~/.claude-buddy/animations)
#
# Video có kênh trong suốt (ProRes 4444 .mov, WebM VP9 alpha, GIF trong suốt) giữ nguyên độ trong suốt.
set -e
IN="$1"; NAME="$2"
[ -n "$IN" ] && [ -n "$NAME" ] || { sed -n '2,16p' "$0"; exit 1; }
shift 2
FPS=20; WIDTH=360; CHROMA=""; SIM=0.25; USE=""; REMBG=0; OUTROOT="$HOME/.claude-buddy/animations"
while [ $# -gt 0 ]; do
  case "$1" in
    --fps) FPS="$2"; shift ;;
    --width) WIDTH="$2"; shift ;;
    --chroma) CHROMA="${2#\#}"; shift ;;
    --similarity) SIM="$2"; shift ;;
    --use) USE="$2"; shift ;;
    --rembg) REMBG=1 ;;
    --out) OUTROOT="$2"; shift ;;
  esac
  shift
done
command -v ffmpeg >/dev/null || { echo "Cần ffmpeg (brew install ffmpeg)"; exit 1; }
[ -f "$IN" ] || { echo "Không thấy file: $IN"; exit 1; }

OUT="$OUTROOT/$NAME"
rm -rf "$OUT"; mkdir -p "$OUT/frames"
DEC=()
case "$IN" in *.webm|*.WEBM) DEC=(-c:v libvpx-vp9) ;; esac
VF="fps=$FPS,scale=$WIDTH:-2:flags=lanczos"
[ -n "$CHROMA" ] && VF="$VF,colorkey=0x$CHROMA:$SIM:0.08"
ffmpeg -loglevel error -y "${DEC[@]}" -i "$IN" -vf "$VF,format=rgba" "$OUT/frames/%04d.png"
if [ "$REMBG" = 1 ]; then
  command -v rembg >/dev/null || { echo "Cần rembg: pip install \"rembg[cpu,cli]\""; exit 1; }
  echo "Đang tách nền bằng AI (lần đầu sẽ tải model, hơi lâu)…"
  TMPD=$(mktemp -d)
  rembg p "$OUT/frames" "$TMPD"
  mv -f "$TMPD"/*.png "$OUT/frames/" && rmdir "$TMPD"
fi
ffmpeg -loglevel error -y -i "$IN" -vn -ac 1 -ar 22050 -c:a pcm_s16le "$OUT/audio.wav" 2>/dev/null || rm -f "$OUT/audio.wav"
N=$(ls "$OUT/frames" | wc -l | tr -d ' ')
printf '{\n  "name": "%s",\n  "fps": %s,\n  "frames": %s\n}\n' "$NAME" "$FPS" "$N" > "$OUT/anim.json"
echo "✅ Đã tạo $OUT ($N khung)"

if [ -n "$USE" ]; then
  KEY="working_animation"; [ "$USE" = "done" ] && KEY="done_animation"
  CFG="$HOME/.claude-buddy/config.json"
  python3 - "$CFG" "$KEY" "$NAME" <<'EOF'
import json, sys
p, k, v = sys.argv[1:4]
d = json.load(open(p)); d[k] = v
json.dump(d, open(p, "w"), indent=2, ensure_ascii=False)
print("   Đã đặt %s = %s trong %s" % (k, v, p))
EOF
fi
