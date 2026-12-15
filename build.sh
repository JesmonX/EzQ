#!/bin/bash
set -eu
cd "$(dirname "$0")"
dest="EzQ.app/Contents"
mkdir -p "$dest/MacOS" "$dest/Resources" Icon.iconset
cat Mark.swift icon.swift | swift -
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" Icon.png --out "Icon.iconset/icon_${size}x${size}.png" >/dev/null
  sips -z "$((2*size))" "$((2*size))" Icon.png --out "Icon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns Icon.iconset -o "$dest/Resources/Icon.icns"
cp Info.plist "$dest/"
tmp=$(mktemp -d)
for arch in x86_64 arm64; do
  swiftc -O -swift-version 6 -target "$arch-apple-macosx14.0" main.swift Queue.swift Mark.swift -o "$tmp/$arch"
done
lipo -create "$tmp/x86_64" "$tmp/arm64" -output "$dest/MacOS/EzQ"
codesign --force --sign - "EzQ.app"
codesign --verify --strict "EzQ.app"
