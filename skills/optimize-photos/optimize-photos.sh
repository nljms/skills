#!/usr/bin/env bash
# Shrinks photos for the web without visible quality loss. Originals are never touched.
#
#   scripts/optimize-photos.sh <file-or-folder>...
#   MAX=3000 QUALITY=90 OUT=~/Desktop/web scripts/optimize-photos.sh ~/Pictures/trip
#
# MAX      longest side in px (default 2560, smaller photos are never upscaled)
# QUALITY  JPEG quality 0-100 (default 85, visually lossless for photos)
# OUT      output folder (default ./optimized)
#
# JPG/HEIC/TIFF come out as JPEG, PNG stays PNG. Colour profile is kept.
# Uses macOS `sips`; strips GPS location too if `exiftool` is installed.
set -euo pipefail

MAX=${MAX:-2560}
QUALITY=${QUALITY:-85}
OUT=${OUT:-optimized}

[ $# -gt 0 ] || { sed -n '2,11p' "$0"; exit 1; }
command -v sips >/dev/null || { echo "needs macOS sips" >&2; exit 1; }
mkdir -p "$OUT"

before=0 after=0
while IFS= read -r -d '' f; do
  name=$(basename "${f%.*}")
  ext=$(tr '[:upper:]' '[:lower:]' <<<"${f##*.}")
  if [ "$ext" = png ]; then fmt=png dest="$OUT/$name.png"; else fmt=jpeg dest="$OUT/$name.jpg"; fi

  w=$(sips -g pixelWidth "$f" | awk '/pixelWidth/{print $2}')
  h=$(sips -g pixelHeight "$f" | awk '/pixelHeight/{print $2}')
  resize=()
  [ $(( w > h ? w : h )) -gt "$MAX" ] && resize=(-Z "$MAX")

  sips ${resize[@]+"${resize[@]}"} -s format "$fmt" -s formatOptions "$QUALITY" "$f" --out "$dest" >/dev/null
  command -v exiftool >/dev/null && exiftool -q -overwrite_original -gps:all= "$dest"

  in=$(stat -f%z "$f"); out=$(stat -f%z "$dest")
  # Already well compressed and same type? Keep the original instead of a bigger copy.
  if [ "$out" -ge "$in" ] && [[ $ext =~ ^(jpe?g|png)$ ]]; then cp "$f" "$dest"; out=$in; fi

  before=$((before + in)); after=$((after + out))
  printf '%-40s %6d KB -> %6d KB\n' "$(basename "$f")" $((in / 1024)) $((out / 1024))
done < <(find "$@" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.heic' -o -iname '*.heif' \
                              -o -iname '*.png' -o -iname '*.tif' -o -iname '*.tiff' \) -print0)

[ "$before" -gt 0 ] || { echo "no photos found"; exit 0; }
echo "total: $((before / 1024)) KB -> $((after / 1024)) KB ($(( 100 - after * 100 / before ))% smaller), saved to $OUT/"
