#!/bin/zsh
set -e
cd "$(dirname "$0")"
APP=build/Signpost.app
rm -rf build && mkdir -p $APP/Contents/MacOS $APP/Contents/Resources build/Signpost.iconset

# App icon
swift icon.swift build/icon_1024.png
for s in 16 32 128 256 512; do
  sips -z $s $s build/icon_1024.png --out build/Signpost.iconset/icon_${s}x${s}.png >/dev/null
  sips -z $((s*2)) $((s*2)) build/icon_1024.png --out build/Signpost.iconset/icon_${s}x${s}@2x.png >/dev/null
done
iconutil -c icns build/Signpost.iconset -o $APP/Contents/Resources/AppIcon.icns

swiftc -O -swift-version 5 main.swift -o $APP/Contents/MacOS/Signpost
cp Info.plist $APP/Contents/
codesign --force --sign - $APP
echo "Built: $APP"
