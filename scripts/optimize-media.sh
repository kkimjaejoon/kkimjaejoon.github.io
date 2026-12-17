#!/bin/bash
# ─────────────────────────────────────────────────────────────
# 작품 폴더의 사진·스니펫 영상을 웹용 크기로 줄여준다.
#
#   사용법:  ./scripts/optimize-media.sh 작품이름      (예: ./scripts/optimize-media.sh eh)
#            ./scripts/optimize-media.sh --all          (모든 작품)
#
#   - 사진: 긴 변 2000px, JPEG 품질 82로 변환 (PNG/HEIC/TIFF도 JPG로 바꿈)
#           이미 충분히 작은 사진은 건너뜀 → 여러 번 실행해도 화질이 계속 떨어지지 않음
#   - snippet.mp4 / snippet.mov: 가로 1280px, 소리 제거, H.264로 다시 인코딩
#           (3MB 이하면 건너뜀)
#   - snippet.jpg가 없으면 스니펫 영상 첫 프레임으로 만들어줌
#
#   주의: 파일을 덮어쓴다. 원본은 따로 보관해두고 복사본을 넣을 것.
#   필요: macOS 기본 sips (또는 ImageMagick), ffmpeg (brew install ffmpeg)
# ─────────────────────────────────────────────────────────────
set -eu

MAX_PX=2000          # 사진 긴 변 최대 크기
JPEG_QUALITY=82      # 사진 품질 (0-100)
SKIP_KB=800          # 이 크기 이하 + MAX_PX 이하 JPG는 건너뜀
VIDEO_WIDTH=1280     # 스니펫 가로 크기
VIDEO_CRF=26         # 스니펫 화질 (낮을수록 고화질·큰 용량, 23~28 권장)
VIDEO_SKIP_MB=3      # 이 크기 이하 스니펫은 건너뜀

cd "$(dirname "$0")/.."

if command -v sips >/dev/null 2>&1; then IMG_TOOL=sips
elif command -v magick >/dev/null 2>&1; then IMG_TOOL=magick
elif command -v convert >/dev/null 2>&1; then IMG_TOOL=convert
else echo "사진 변환 도구가 없어요 (sips 또는 ImageMagick 필요)"; exit 1; fi

filesize_kb() { echo $(( $(wc -c < "$1") / 1024 )); }

long_side() {
  if [ "$IMG_TOOL" = sips ]; then
    sips -g pixelWidth -g pixelHeight "$1" 2>/dev/null | awk '/pixel(Width|Height)/{ if ($2>m) m=$2 } END{print m+0}'
  else
    if [ "$IMG_TOOL" = magick ]; then id_cmd="magick identify"; else id_cmd="identify"; fi
    $id_cmd -format "%w %h" "$1[0]" | awk '{print ($1>$2)?$1:$2}'
  fi
}

optimize_image() {
  src="$1"
  name="$(basename "$src")"
  base="${src%.*}"
  ext="$(echo "${src##*.}" | tr '[:upper:]' '[:lower:]')"
  out="$base.jpg"
  side="$(long_side "$src")"

  if [ "$ext" = jpg ] && [ "$side" -le "$MAX_PX" ] && [ "$(filesize_kb "$src")" -le "$SKIP_KB" ]; then
    echo "  건너뜀  $name"
    return
  fi

  before="$(filesize_kb "$src")"
  tmp="$base.__tmp__.jpg"
  if [ "$IMG_TOOL" = sips ]; then
    if [ "$side" -gt "$MAX_PX" ]; then
      sips -Z "$MAX_PX" -s format jpeg -s formatOptions "$JPEG_QUALITY" "$src" --out "$tmp" >/dev/null
    else
      sips -s format jpeg -s formatOptions "$JPEG_QUALITY" "$src" --out "$tmp" >/dev/null
    fi
  else
    "$IMG_TOOL" "$src[0]" -auto-orient -resize "${MAX_PX}x${MAX_PX}>" -quality "$JPEG_QUALITY" -strip "$tmp"
  fi

  if [ "$ext" = jpg ]; then
    mv "$tmp" "$src"
  else
    mv "$tmp" "$out"
    rm "$src"
  fi
  echo "  사진    $name  ${before}KB → $(filesize_kb "$out")KB"
}

optimize_snippet() {
  src="$1"
  dir="$(dirname "$src")"
  out="$dir/snippet.mp4"
  if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "  ffmpeg이 없어 영상은 건너뜀 (brew install ffmpeg)"; return
  fi

  if [ "$src" = "$out" ] && [ "$(filesize_kb "$src")" -le $((VIDEO_SKIP_MB * 1024)) ]; then
    echo "  건너뜀  snippet.mp4"
  else
    before="$(filesize_kb "$src")"
    tmp="$dir/__tmp__snippet.mp4"
    ffmpeg -loglevel error -y -i "$src" -an \
      -vf "scale='min($VIDEO_WIDTH,iw)':-2" \
      -c:v libx264 -preset slow -crf "$VIDEO_CRF" -pix_fmt yuv420p -movflags +faststart \
      "$tmp"
    if [ "$src" != "$out" ]; then rm "$src"; fi
    mv "$tmp" "$out"
    echo "  영상    snippet  ${before}KB → $(filesize_kb "$out")KB"
  fi

  if [ ! -f "$dir/snippet.jpg" ]; then
    ffmpeg -loglevel error -y -i "$out" -frames:v 1 -q:v 3 "$dir/snippet.jpg"
    echo "  포스터  snippet.jpg 생성 (영상 첫 프레임)"
  fi
}

optimize_work() {
  dir="assets/works/$1"
  if [ ! -d "$dir" ]; then echo "폴더가 없어요: $dir"; exit 1; fi
  echo "▶ $1"
  for f in "$dir"/*; do
    [ -f "$f" ] || continue
    stem="$(basename "${f%.*}")"
    case "$(echo "${f##*.}" | tr '[:upper:]' '[:lower:]')" in
      jpg|jpeg|png|heic|tif|tiff|webp) optimize_image "$f" ;;
      mp4|mov|m4v) if [ "$stem" = snippet ]; then optimize_snippet "$f"; fi ;;
    esac
  done
}

if [ $# -eq 0 ]; then
  sed -n '3,9p' "$0"; exit 1
elif [ "$1" = "--all" ]; then
  for d in assets/works/*/; do optimize_work "$(basename "$d")"; done
else
  for w in "$@"; do optimize_work "$w"; done
fi
echo "완료"
