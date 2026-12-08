#!/usr/bin/env bash
# Install Raycast's built-in command icons into ~/.config/sass/icons.
#
#   ./raycast-icons.sh [Raycast.dmg]
#
# With no argument it downloads the current macOS build from raycast.com and
# extracts it with 7z — no Mac and no VM needed. The icons are Raycast assets,
# so they stay local (sass/icons/ is git-ignored) and are only used on this
# machine.
set -euo pipefail

DMG="${1:-}"
ICONS="$HOME/.config/sass/icons"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ -z "$DMG" ]; then
  echo "== downloading Raycast"
  DMG="$TMP/Raycast.dmg"
  curl -sL --max-time 600 -o "$DMG" "https://www.raycast.com/download/mac"
fi

[ -f "$DMG" ] || { echo "no such dmg: $DMG" >&2; exit 1; }

echo "== extracting $DMG"
7z x -y -o"$TMP/extract" "$DMG" >/dev/null

FRONTEND="$(find "$TMP/extract" -type d -path '*Contents/Resources/*.bundle/Contents/Resources/frontend' | head -1)"
[ -n "$FRONTEND" ] || { echo "frontend bundle not found in dmg" >&2; exit 1; }

mkdir -p "$ICONS"
count=0
for file in "$FRONTEND"/extension-*_large-*.png; do
  [ -e "$file" ] || continue
  name="$(basename "$file")"
  name="${name#extension-}"
  name="${name%%_large-*}"
  cp "$file" "$ICONS/$name.png"
  count=$((count + 1))
done

echo "installed $count icons into $ICONS"
ls "$ICONS"
