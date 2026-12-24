#!/bin/bash
# Hide JankyBorders when the focused AeroSpace workspace has <= 1 window,
# and keep active_color synced with ~/.local/state/theme/current.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

pgrep -xq borders || exit 0

count="$(aerospace list-windows --workspace focused --count 2>/dev/null || echo 0)"

if [ "${count:-0}" -le 1 ]; then
  borders active_color=0x00000000
else
  _theme="$(cat "$HOME/.local/state/theme/current" 2>/dev/null || echo dark)"
  if [ "$_theme" = "light" ] && [ -f "$HOME/.config/borders/colors-light.sh" ]; then
    source "$HOME/.config/borders/colors-light.sh"
  elif [ -f "$HOME/.config/borders/colors-dark.sh" ]; then
    source "$HOME/.config/borders/colors-dark.sh"
  fi
  borders "active_color=${BORDER_ACTIVE_COLOR:-0xfff94dff}"
fi
