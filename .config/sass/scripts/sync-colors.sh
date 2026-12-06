#!/usr/bin/env bash
# Derive Sass's colors.toml from the live wallust palette.
set -euo pipefail
CSS="$HOME/.config/waybar/wallust/colors-waybar.css"
OUT="$HOME/.local/state/sass/current/colors.toml"
[[ -f "$CSS" ]] || exit 0
get() { sed -nE "s/^@define-color $1 (alpha\()?(#[0-9A-Fa-f]{6}).*/\2/p" "$CSS" | head -1; }
bg=$(get background); fg=$(get foreground)
c0=$(get color0); c1=$(get color1); c3=$(get color3)
c4=$(get color4); c8=$(get color8); c15=$(get color15)
mkdir -p "$(dirname "$OUT")"
cat > "$OUT" <<TOML
mode = "dark"
background = "${bg:-#101010}"
foreground = "${fg:-#d0d0d0}"
accent = "${c4:-#7aa2f7}"
muted = "${c8:-#666666}"
urgent = "${c1:-#f7768e}"
warning = "${c3:-#e0af68}"
selection = "${c8:-#444444}"
dark_background = "${c0:-#0a0a0a}"
lighter_background = "${c8:-#333333}"
light_foreground = "${c15:-#d0d0d0}"
bright_foreground = "${c15:-#e0e0e0}"
TOML
