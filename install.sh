#!/bin/bash
set -e
cd "$(dirname "$0")"
[ -d build/EyeBreak.app ] || ./build.sh
mkdir -p ~/Applications ~/Library/LaunchAgents
launchctl bootout gui/$UID/local.eyebreak202020 2>/dev/null || true
rm -rf ~/Applications/EyeBreak.app
cp -R build/EyeBreak.app ~/Applications/
cat > ~/Library/LaunchAgents/local.eyebreak202020.plist <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>local.eyebreak202020</string>
<key>ProgramArguments</key><array><string>$HOME/Applications/EyeBreak.app/Contents/MacOS/EyeBreak</string></array>
<key>RunAtLoad</key><true/>
<key>KeepAlive</key><true/>
<key>ProcessType</key><string>Background</string>
</dict></plist>
PL
launchctl bootstrap gui/$UID ~/Library/LaunchAgents/local.eyebreak202020.plist
echo "Installed. Runs now and at every login."
