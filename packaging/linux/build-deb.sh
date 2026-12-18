#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
venv="$root/venv"
dist="$root/dist/linux"
binary="$dist/pixelcatchr"
version="1.0"
arch="$(dpkg --print-architecture)"
package="$dist/pixelcatchr_${version}_${arch}.deb"
stage="$(mktemp -d)"

trap 'rm -rf "$stage"' EXIT

if [[ ! -x "$binary" ]]; then
    "$root/packaging/linux/build.sh"
fi

mkdir -p \
    "$stage/DEBIAN" \
    "$stage/usr/bin" \
    "$stage/usr/share/applications" \
    "$stage/usr/share/icons/hicolor/256x256/apps"

cp "$binary" "$stage/usr/bin/pixelcatchr"
chmod 0755 "$stage/usr/bin/pixelcatchr"

cp "$root/packaging/linux/pixelcatchr.desktop" \
    "$stage/usr/share/applications/pixelcatchr.desktop"

"$venv/bin/python" - <<PY
from pathlib import Path
from PIL import Image

source = Path("$root/assets/icon.png")
destination = Path("$stage/usr/share/icons/hicolor/256x256/apps/pixelcatchr.png")
image = Image.open(source).convert("RGBA")
image.thumbnail((256, 256), Image.Resampling.LANCZOS)
canvas = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
canvas.alpha_composite(image, ((256 - image.width) // 2, (256 - image.height) // 2))
canvas.save(destination)
PY

cat > "$stage/DEBIAN/control" <<EOF
Package: pixelcatchr
Version: $version
Section: graphics
Priority: optional
Architecture: $arch
Maintainer: Edson Jahir García Quirós
Depends: libc6 (>= 2.34), libxkbcommon-x11-0, libxcb-cursor0, libxcb-xinerama0, libxcb-xinput0, libxcb-xkb1, libxcb-icccm4, libxcb-image0, libxcb-keysyms1, libxcb-render-util0, libxcb-util1, libegl1, libgl1, libdbus-1-3, libfontconfig1, libfreetype6, libglib2.0-0
Description: PixelCatchr screen capture and annotation tool
 PixelCatchr captures selected screen areas or the full desktop and lets users
 annotate, copy, and save the resulting image.
EOF

cat > "$stage/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database /usr/share/applications >/dev/null 2>&1 || true
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t /usr/share/icons/hicolor >/dev/null 2>&1 || true
fi

exit 0
EOF

chmod 0755 "$stage/DEBIAN/postinst"
dpkg-deb --root-owner-group --build "$stage" "$package"

printf 'Debian package: %s\n' "$package"
