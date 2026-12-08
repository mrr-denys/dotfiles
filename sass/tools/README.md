# Raycast assets

No macOS VM is required. The Raycast `.dmg` is a plain HFS+ image inside a
UDIF wrapper, and `7z` extracts it on Linux. The app bundle contains the real
built-in command icons and the whole frontend bundle (CSS, TSX, JS).

## Icons

```bash
# downloads the current build and installs the command icons
sass/tools/raycast-icons.sh

# or from a dmg you already have
sass/tools/raycast-icons.sh ~/Downloads/Raycast.dmg
```

Icons land in `~/.config/sass/icons/` as `clipboard-history.png`,
`quicklinks.png`, `snippets.png`, `calculator.png`, `emoji-picker.png`,
`file-search.png`, `screenshots.png`, `translator.png`, `notes.png`, … and are
git-ignored because they are Raycast assets that stay on this machine.

Menu entries reference them with `"iconFile": "~/.config/sass/icons/<name>.png"`.
`ResultRow` prefers `iconFile`, then `thumbnail`, then `iconName`, then a glyph.

## Frontend bundle

`Raycast.app/Contents/Resources/macos-app_RaycastDesktopApp.bundle/Contents/Resources/frontend`
holds the compiled UI: hundreds of PNG/SVG assets, per-view CSS and the TSX/JS
for the AI chat, calculator, translator, clipboard views, windows, store, etc.
That is the source of truth for spacing, colours, radii and view behaviour when
we need to match something beyond the icon art.

## If you still want a VM

`raycast-extract.sh` packages the app bundle plus `assetutil --info` metadata
from a real macOS install (e.g. a VM). It is only useful when you want the
native `Assets.car` renditions that are not present as loose files. The DMG
path above already covers the UI assets.
