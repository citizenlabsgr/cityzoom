#!/usr/bin/env bash
# Regenerate favicons / Apple touch / PWA icons from src/logo.png into images/.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

outdir=images
favicon_png="$outdir/favicon-196.png"
favicon_ico="$outdir/favicon.ico"
square="$outdir/.favicon-square.png"

rm -f "$outdir"/*.png "$outdir"/*.ico

npx --yes pwa-asset-generator@latest src/logo.png "$outdir" \
  --icon-only \
  --favicon \
  --type png \
  --padding "0" \
  --opaque true \
  --background "#e9e1c2" \
  --manifest "$outdir/site.webmanifest" \
  --path /images \
  --path-override /images

# Round favicon only — Apple/PWA icons stay full-bleed for OS masking.
# Build .ico from the square source with per-size masks so downscaling does not
# soften corners into a square-looking fringe.
cp "$favicon_png" "$square"

round_icon() {
  local src=$1 size=$2 radius=$3 dest=$4
  local mask
  mask="$(mktemp "$outdir/.mask.XXXXXX.png")"
  magick -size "${size}x${size}" xc:none \
    -draw "roundrectangle 0,0 $((size - 1)),$((size - 1)) ${radius},${radius}" \
    "$mask"
  magick "$src" -resize "${size}x${size}" "$mask" -compose copy_opacity -composite "$dest"
  rm -f "$mask"
}

round_icon "$square" 196 24 "$favicon_png"

tmp48="$(mktemp "$outdir/.ico48.XXXXXX.png")"
tmp32="$(mktemp "$outdir/.ico32.XXXXXX.png")"
tmp16="$(mktemp "$outdir/.ico16.XXXXXX.png")"
round_icon "$square" 48 6 "$tmp48"
round_icon "$square" 32 4 "$tmp32"
round_icon "$square" 16 2 "$tmp16"
magick "$tmp48" "$tmp32" "$tmp16" "$favicon_ico"
rm -f "$square" "$tmp48" "$tmp32" "$tmp16"
