#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CONFIG_DIR/colors.sh"

shell_quote() {
  printf "'%s'" "${1//\'/\'\\\'\'}"
}

toggle_mic_mute() {
  NEW_INPUT_VOLUME="$(osascript \
    -e 'set cur to input volume of (get volume settings)' \
    -e 'if cur is missing value then return ""' \
    -e 'if cur > 0 then' \
    -e 'set volume input volume 0' \
    -e 'return 0' \
    -e 'else' \
    -e 'set volume input volume 100' \
    -e 'return 100' \
    -e 'end if' 2>/dev/null || true)"

  if [[ "$NEW_INPUT_VOLUME" =~ ^[0-9]+$ ]]; then
    "$SCRIPT_DIR/mic.sh"
  fi

  "$SCRIPT_DIR/close_popups.sh"
}

toggle_mics_dropdown() {
  "$SCRIPT_DIR/close_popups.sh" mic

  args=(--remove '/mic.device\.*/' --set mic popup.drawing=toggle)

  if command -v SwitchAudioSource >/dev/null; then
    COUNTER=0
    CURRENT="$(SwitchAudioSource -t input -c)"
    while IFS= read -r device; do
      [ -n "$device" ] || continue
      COLOR=$GREY
      if [ "$device" = "$CURRENT" ]; then
        COLOR=$WHITE
      fi
      QUOTED_DEVICE="$(shell_quote "$device")"
      args+=(--add item mic.device.$COUNTER popup.mic \
             --set mic.device.$COUNTER width=260 \
                                      icon.drawing=off \
                                      label="$device" \
                                      label.width=260 \
                                      label.align=left \
                                      label.padding_left=10 \
                                      label.padding_right=0 \
                                      label.color="$COLOR" \
                                      background.drawing=off \
                   click_script="SwitchAudioSource -t input -s ${QUOTED_DEVICE} && sketchybar --set /mic.device\\.*/ label.color=$GREY --set \"\$NAME\" label.color=$WHITE --set mic popup.drawing=off")
      COUNTER=$((COUNTER + 1))
    done <<< "$(SwitchAudioSource -a -t input)"
  fi

  sketchybar -m "${args[@]}" > /dev/null
}

if [ "$BUTTON" = "right" ]; then
  toggle_mic_mute
else
  toggle_mics_dropdown
fi
