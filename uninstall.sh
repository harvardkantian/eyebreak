#!/bin/bash
launchctl bootout gui/$UID/local.eyebreak202020 2>/dev/null || true
rm -f ~/Library/LaunchAgents/local.eyebreak202020.plist
rm -rf ~/Applications/EyeBreak.app
echo "Uninstalled."
