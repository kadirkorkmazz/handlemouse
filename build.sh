#!/bin/bash
# Builds dist/HandleMouse.app (Apple silicon + Intel) and a zip of it.
# With --release, Apple also notarizes the app. This needs a Developer ID certificate and a login saved once with
# "xcrun notarytool store-credentials notary".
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
rm -rf dist && mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
lipo -create "${binaries[@]}" -output "$app/Contents/MacOS/HandleMouse"
strip -S "$app/Contents/MacOS/HandleMouse" # debug symbols contain the paths of this Mac
rm -rf .build/AppIcon.iconset
swift scripts/make-icon.swift .build/AppIcon.iconset
iconutil -c icns .build/AppIcon.iconset -o "$app/Contents/Resources/AppIcon.icns"
cp LICENSE THIRD_PARTY_NOTICES.md "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleLocalizations</key><array><string>en</string><string>de</string><string>es</string><string>fr</string><string>tr</string></array>
  <key>CFBundleIdentifier</key><string>io.github.kadirkorkmazz.handlemouse</string>
  <key>CFBundleName</key><string>HandleMouse</string>
  <key>CFBundleExecutable</key><string>HandleMouse</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.2</string>
  <key>CFBundleVersion</key><string>6</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
P
# The same certificate keeps the Accessibility permission across updates. An ad hoc signature does not.
identity="Developer ID Application"
if security find-identity -v -p codesigning | grep -F "\"$identity: " > /dev/null; then
  codesign --force --options runtime --timestamp --sign "$identity" "$app"
elif [ "${1:-}" = --release ]; then
  echo "No valid \"$identity\" certificate" >&2
  exit 1
else
  echo "No \"$identity\" certificate: signing ad hoc"
  codesign --force --sign - "$app"
fi
ditto -c -k --keepParent "$app" dist/HandleMouse.zip
if [ "${1:-}" = --release ]; then
  xcrun notarytool submit dist/HandleMouse.zip --keychain-profile notary --wait
  xcrun stapler staple "$app" # fails if Apple did not accept the app
  ditto -c -k --keepParent "$app" dist/HandleMouse.zip
fi
echo "OK: $app"
