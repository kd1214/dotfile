#!/bin/bash

# Close all bar popups except an optional item name passed as $1.
EXCEPT="${1:-}"
POPUP_ITEMS=(volume_icon mic apple.logo timer cpu.graph ram.graph gpu.graph)

args=()
for item in "${POPUP_ITEMS[@]}"; do
  [ "$item" = "$EXCEPT" ] && continue
  args+=(--set "$item" popup.drawing=off)
done

sketchybar "${args[@]}"
