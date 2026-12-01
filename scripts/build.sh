#!/bin/bash
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
output="${1:-$root/KeepAwake.app}"
if [ -e "$output" ]; then
  echo "输出路径已存在，请传入一个新路径。" >&2
  exit 1
fi

mkdir -p "$output/Contents/MacOS" "$output/Contents/Resources"
xcrun swiftc -O -target arm64-apple-macos11.0 \
  "$root/Sources/WakeSession.swift" "$root/Sources/main.swift" \
  -o "$output/Contents/MacOS/KeepAwake"
cp "$root/Assets/Info.plist" "$output/Contents/Info.plist"
cp "$root/Assets/KeepAwake.icns" "$output/Contents/Resources/KeepAwake.icns"
codesign --force --sign - --timestamp=none "$output"
codesign --verify --strict "$output"
