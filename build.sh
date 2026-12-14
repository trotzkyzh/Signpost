#!/bin/zsh
set -e
cd "$(dirname "$0")"
APP=build/Signpost.app
rm -rf build && mkdir -p $APP/Contents/MacOS
swiftc -O -swift-version 5 main.swift -o $APP/Contents/MacOS/Signpost
cp Info.plist $APP/Contents/
codesign --force --sign - $APP
echo "Built: $APP"
