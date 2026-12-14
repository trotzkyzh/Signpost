#!/bin/zsh
set -e
cd "$(dirname "$0")"
APP=build/BrowserWahl.app
rm -rf build && mkdir -p $APP/Contents/MacOS
swiftc -O -swift-version 5 main.swift -o $APP/Contents/MacOS/BrowserWahl
cp Info.plist $APP/Contents/
codesign --force --sign - $APP
echo "OK: $APP"
