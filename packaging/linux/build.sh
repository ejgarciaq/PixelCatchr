#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
venv="$root/venv"
dist="$root/dist/linux"
build="$root/build/linux"
spec="$root/packaging/linux/pixelcatchr.spec"

if [[ ! -x "$venv/bin/python" ]]; then
    python3 -m venv "$venv"
fi

"$venv/bin/python" -m pip install --upgrade pip
"$venv/bin/python" -m pip install \
    -r "$root/requirements.txt" \
    -r "$root/requirements-build.txt"

mkdir -p "$dist" "$build"
"$venv/bin/python" -m PyInstaller \
    --clean \
    --noconfirm \
    --distpath "$dist" \
    --workpath "$build" \
    "$spec"

printf 'Standalone executable: %s/pixelcatchr\n' "$dist"
