#!/usr/bin/env bash
# Build ~/.local/bin/appearance-watch and install/reload its macOS LaunchAgent.
set -euo pipefail

THEME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LABEL="com.dotfile.appearance-watch"
LEGACY_LABEL="com.dotfiles.appearance-watch"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
BIN="$HOME/.local/bin/appearance-watch"

make -C "$THEME_DIR" install

mkdir -p "$HOME/Library/LaunchAgents" "$HOME/.local/state/theme"
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>$BIN</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>ProcessType</key>
  <string>Interactive</string>
</dict>
</plist>
EOF

UID_NUM="$(id -u)"
# Clean up legacy com.dotfiles.appearance-watch LaunchAgent if present.
launchctl bootout "gui/$UID_NUM/$LEGACY_LABEL" >/dev/null 2>&1 || true
rm -f "$HOME/Library/LaunchAgents/$LEGACY_LABEL.plist"
launchctl bootout "gui/$UID_NUM/$LABEL" >/dev/null 2>&1 || true
# Wait briefly for launchd to finish tearing down the previous instance.
for _ in 1 2 3 4 5 6 7 8 9 10; do
  launchctl print "gui/$UID_NUM/$LABEL" >/dev/null 2>&1 || break
  sleep 0.1
done
launchctl bootstrap "gui/$UID_NUM" "$PLIST"
echo "Installed and started $LABEL ($BIN)"
