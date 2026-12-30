#!/bin/bash

# Click the clock to hide the status cluster, then click again to bring it back.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CACHE_DIR="${HOME}/.cache/sketchybar"
FLAG="${CACHE_DIR}/zen.on"

zen_on() {
  mkdir -p "$CACHE_DIR"
  touch "$FLAG"
  sketchybar --set volume drawing=off \
             --set volume_icon drawing=off \
             --set wifi drawing=off \
             --set dnd drawing=off \
             --set timer drawing=off \
             --set disk.graph drawing=off \
             --set disk.top drawing=off \
             --set disk.percent drawing=off \
             --set gpu.graph drawing=off \
             --set gpu.top drawing=off \
             --set gpu.percent drawing=off
}

zen_off() {
  rm -f "$FLAG"
  sketchybar --set volume drawing=on \
             --set volume_icon drawing=on \
             --set wifi drawing=on \
             --set timer drawing=on \
             --set disk.graph drawing=on \
             --set disk.top drawing=on \
             --set disk.percent drawing=on \
             --set gpu.graph drawing=on \
             --set gpu.top drawing=on \
             --set gpu.percent drawing=on
  "$SCRIPT_DIR/dnd.sh"
}

if [ -f "$FLAG" ]; then
  zen_off
else
  zen_on
fi
