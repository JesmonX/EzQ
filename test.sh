#!/bin/bash
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
swiftc -swift-version 6 -parse-as-library Tests/Fixture.swift -o "$tmp/Fixture"
swiftc -swift-version 6 Queue.swift Tests/Check.swift -o "$tmp/Check"
for app in Accept Cancel Tray; do
  mkdir -p "$tmp/$app.app/Contents/MacOS"
  cp "$tmp/Fixture" "$tmp/$app.app/Contents/MacOS/EzQ"
  sed "s/space.2h3ngy4n.EzQ/local.gqtest.$app/g; /CFBundleName/s/EzQ/$app/" Info.plist > "$tmp/$app.app/Contents/Info.plist"
  codesign -s - "$tmp/$app.app"
done
cd "$tmp"
./Check
