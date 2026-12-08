# Raycast asset extraction

Goal: pull the real icon art and style constants out of a Raycast install so
Sass can match it, instead of guessing.

## Reality check on `/usr/bin/assetutil`

- It exists on macOS (`/usr/bin/assetutil`) and is the tool that *lists* what is
  inside a `.car` asset catalog.
- It is a Mach-O binary linked against macOS frameworks. It cannot be copied to
  Linux and run there.
- It does not export pixels. For actual PNGs use `cartool` or `acextract`
  (the script tries both and falls back to copying the `.car` raw — those can
  be parsed off-device later).

## macOS VM path

1. Create a macOS VM (UTM/QEMU or VMware). 40 GB disk, 8 GB RAM minimum.
   Note: Apple's licence only allows macOS virtualisation on Apple hardware.
2. Install Raycast from <https://www.raycast.com/download/mac> (drag to
   `/Applications`). You do **not** need to sign in — the assets are on disk.
3. Copy `raycast-extract.sh` into the VM and run:

   ```bash
   chmod +x raycast-extract.sh
   ./raycast-extract.sh
   ```

   It copies loose resources, every `.car`, `assetutil --info` JSON, the
   `.jsbundle`/`app.asar`, and zips everything to `~/raycast-dump.zip`.

4. Move the zip to the Linux box (shared folder, `scp`, or a cloud drive) and
   put it in `/tmp/opencode/`.

## What we do with the dump on Linux

- **Icons** — map catalog names to menu entries, add an `iconFile` field to the
  menu schema so `ResultRow` can load local PNGs directly (no `~/.local/share`
  writes).
- **Style** — Raycast uses React Native for macOS, so the `.jsbundle` is plain
  JS. REA can read it here on Linux to recover colours, radii, sizes, view
  modes and icon names for the detail pane, AI view, calculator and translator.
- **Coverage** — this is how we get *all* the built-in command icons
  (Clipboard, Quicklinks, Snippets, Calculator, AI, File Search, Notes, Focus,
  Emoji, Screenshots, Translate, Calendar, Window Management), not just one.
