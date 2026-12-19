#!/bin/sh
# Baut AVI, testet und legt die startfähige App in dist/ ab (macOS).
set -eu
cd "$(dirname "$0")"
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
ctest --test-dir build --output-on-failure
rm -rf dist && mkdir -p dist
cmake --install build --prefix "$PWD/dist" >/dev/null 2>&1 || true
rm -rf dist/bin dist/qml dist/lib
app="dist/Acroamatic Vril Impostator.app"
[ -d "$app" ] || cp -R "build/Acroamatic Vril Impostator.app" dist/
cmake --install build --component qml-module --prefix "$PWD/$app/Contents/Resources"
codesign --force --deep --sign - "$app"
