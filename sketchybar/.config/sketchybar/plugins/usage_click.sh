#!/bin/bash

# Right click toggles the stats popup of the clicked CPU, RAM or GPU widget and
# closes all other popups; left click opens Activity Monitor.
# Usage: usage_click.sh <popup item>, one of cpu.graph, ram.graph or gpu.graph.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$BUTTON" = "right" ]; then
  "$SCRIPT_DIR/close_popups.sh" "$1"
  sketchybar --set "$1" popup.drawing=toggle
else
  "$SCRIPT_DIR/close_popups.sh"
  eval "$ACTIVITY_MONITOR_CLICK_SCRIPT"
fi
