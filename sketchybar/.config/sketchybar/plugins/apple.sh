#!/bin/bash

export PATH="/opt/homebrew/bin:$PATH"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$1" = "bluetooth" ]; then
  sketchybar --set apple.logo popup.drawing=off
  if command -v blueutil >/dev/null 2>&1; then
    blueutil --power toggle
  else
    open "x-apple.systempreferences:com.apple.BluetoothSettings"
  fi
  exit 0
fi

if [ "$1" = "restart" ]; then
  sketchybar --set apple.logo popup.drawing=off
  answer=$(osascript -e 'display dialog "重新启动这台 Mac？" buttons {"取消", "重新启动"} default button "取消"' -e 'button returned of result' 2>/dev/null || true)
  if [ "$answer" = "重新启动" ]; then
    osascript -e 'tell application "System Events" to restart'
  fi
  exit 0
fi

"$SCRIPT_DIR/close_popups.sh" apple.logo
sketchybar --set apple.logo popup.drawing=toggle
