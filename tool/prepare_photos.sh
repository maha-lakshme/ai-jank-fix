#!/usr/bin/env bash
# Copies your photos into assets/photos/: rotated upright, max 1280 px,
# and with ALL metadata (GPS location, phone model, dates) removed.
# Needs ImageMagick:  brew install imagemagick
# Usage:  bash tool/prepare_photos.sh ~/Desktop/raw_photos
set -euo pipefail
src="${1:?pass the folder with your original photos}"
cd "$(dirname "$0")/.."
out="assets/photos"
mkdir -p "$out"
command -v magick >/dev/null || { echo "Install ImageMagick first: brew install imagemagick"; exit 1; }

shopt -s nullglob nocaseglob
i=1
for f in "$src"/*.{jpg,jpeg,heic,png}; do
  name=$(printf "photo_%02d.jpg" "$i")
  magick "$f" -auto-orient -strip -resize '1280x1280>' -quality 85 "$out/$name"
  echo "$f -> $out/$name"
  i=$((i + 1))
done
