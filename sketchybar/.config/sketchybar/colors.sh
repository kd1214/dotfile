#!/bin/bash
# GENERATED from theme/palettes/ — edit the palette, run: python3 theme/gen.py
_theme="$(cat "$HOME/.local/state/theme/current" 2>/dev/null || echo dark)"
if [ "$_theme" = "light" ] && [ -f "$CONFIG_DIR/colors-light.sh" ]; then
  source "$CONFIG_DIR/colors-light.sh"
else
  source "$CONFIG_DIR/colors-dark.sh"
fi
