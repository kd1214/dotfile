#!/bin/bash
# Hide JankyBorders when the focused AeroSpace workspace has <= 1 window.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

pgrep -xq borders || exit 0

count="$(aerospace list-windows --workspace focused --count 2>/dev/null || echo 0)"

if [ "${count:-0}" -le 1 ]; then
  borders active_color=0x00000000
else
  active_color="$(sed -n 's/.*"active_color=\(0x[0-9a-fA-F]*\)".*/\1/p' "$HOME/.config/borders/bordersrc" | head -n 1)"
  borders "active_color=${active_color:-0xfff94dff}"
fi
