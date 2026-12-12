#!/bin/bash
# Builds dist/HandleMouse.app (Apple silicon + Intel) and a zip for the other Mac.
set -euo pipefail
cd "$(dirname "$0")"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
binaries=()
for arch in arm64 x86_64; do
  options=(-c release --product HandleMouse --triple "$arch-apple-macosx13.0" --scratch-path ".build/$arch")
  swift build "${options[@]}"
  binaries+=("$(swift build "${options[@]}" --show-bin-path)/HandleMouse")
done
app=dist/HandleMouse.app
rm -rf dist && mkdir -p "$app/Contents/MacOS"
lipo -create "${binaries[@]}" -output "$app/Contents/MacOS/HandleMouse"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.handlemouse</string>
  <key>CFBundleName</key><string>HandleMouse</string>
  <key>CFBundleExecutable</key><string>HandleMouse</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - "$app"
ditto -c -k --keepParent "$app" dist/HandleMouse.zip
echo "OK: $app"
