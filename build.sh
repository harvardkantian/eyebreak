#!/bin/bash
set -e
cd "$(dirname "$0")"
APP=build/EyeBreak.app
rm -rf build; mkdir -p $APP/Contents/MacOS
swiftc -O src/main.swift -o $APP/Contents/MacOS/EyeBreak
cp src/Info.plist $APP/Contents/Info.plist
codesign --force --sign - $APP
echo "Built $APP"
