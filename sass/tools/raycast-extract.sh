#!/usr/bin/env bash
# Run this INSIDE a macOS VM (or on any Mac) that has Raycast installed.
#
#   ./raycast-extract.sh [Raycast.app] [output-dir]
#
# It collects everything we need to match Raycast's look:
#   - every loose image asset in the app bundle (png/jpg/webp/svg/pdf)
#   - every .car asset catalog, plus `assetutil --info` metadata as JSON
#   - the React Native / Electron bundle (jsbundle / asar) and JSON manifests
#
# Copy the resulting raycast-dump.zip to the Linux box; the icons get wired
# into ~/.config/sass afterwards.
set -euo pipefail

APP="${1:-/Applications/Raycast.app}"
OUT="${2:-$HOME/raycast-dump}"

if [ ! -d "$APP" ]; then
  echo "Raycast.app not found at: $APP" >&2
  exit 1
fi

RES="$APP/Contents/Resources"
mkdir -p "$OUT/resources" "$OUT/car" "$OUT/car-json" "$OUT/manifests"

version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist" 2>/dev/null || echo unknown)
build=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$APP/Contents/Info.plist" 2>/dev/null || echo unknown)
echo "Raycast $version ($build) at $APP"
printf 'version=%s\nbuild=%s\n' "$version" "$build" > "$OUT/manifests/version.txt"

echo "== 1/4 copying loose resources"
rsync -a \
  --include='*/' \
  --include='*.png' --include='*.jpg' --include='*.jpeg' --include='*.webp' \
  --include='*.svg' --include='*.pdf' \
  --include='*.jsbundle' --include='*.asar' --include='*.json' --include='*.plist' \
  --include='*.car' \
  --exclude='*' \
  "$RES/" "$OUT/resources/"

echo "== 2/4 asset catalogs"
find "$RES" -name '*.car' -print0 2>/dev/null | while IFS= read -r -d '' car; do
  base=$(basename "$car")
  echo "   $base"
  cp "$car" "$OUT/car/$base"
  if command -v assetutil >/dev/null 2>&1; then
    assetutil --info "$car" > "$OUT/car-json/${base}.json" 2>/dev/null || true
  fi
done

echo "== 3/4 extracting PNGs from catalogs (optional)"
if command -v cartool >/dev/null 2>&1; then
  find "$OUT/car" -name '*.car' -print0 | while IFS= read -r -d '' car; do
    name=$(basename "$car" .car)
    cartool "$car" "$OUT/car/$name" >/dev/null 2>&1 || true
  done
elif command -v acextract >/dev/null 2>&1; then
  find "$OUT/car" -name '*.car' -print0 | while IFS= read -r -d '' car; do
    name=$(basename "$car" .car)
    mkdir -p "$OUT/car/$name"
    acextract -i "$car" -o "$OUT/car/$name" >/dev/null 2>&1 || true
  done
else
  echo "   no cartool/acextract; catalogs copied raw (Linux can parse them later)"
fi

echo "== 4/4 app metadata"
ls -la "$APP/Contents" > "$OUT/manifests/contents.txt" 2>&1 || true
ls -la "$RES" > "$OUT/manifests/resources.txt" 2>&1 || true
/usr/libexec/PlistBuddy -c 'Print' "$APP/Contents/Info.plist" > "$OUT/manifests/Info.plist.txt" 2>/dev/null || true

echo "== packing"
( cd "$(dirname "$OUT")" && ditto -c -k --sequesterRsrc --keepParent "$(basename "$OUT")" "$OUT.zip" )
echo
echo "Done: $OUT.zip"
echo "Copy it to the Linux machine, e.g. into /tmp/opencode/, then tell the agent."
