#!/bin/bash

export PATH="/opt/homebrew/bin:$PATH"
source "$CONFIG_DIR/colors.sh"

PLAY=
PAUSE=
CACHE_DIR="${HOME}/.cache/sketchybar"
CACHE_KEY="$CACHE_DIR/cliamp-lyrics.key"
CACHE_LYRICS="$CACHE_DIR/cliamp-lyrics.json"
CACHE_STATE="$CACHE_DIR/cliamp-bar.state"

hide() {
  rm -f "$CACHE_STATE"
  sketchybar --set cliamp.prev drawing=off \
             --set cliamp.play drawing=off \
             --set cliamp.next drawing=off \
             --set cliamp.title drawing=off \
             --set cliamp.lyric drawing=off \
             --set cliamp.group drawing=off
}

show() {
  sketchybar --set cliamp.prev drawing=on \
             --set cliamp.play drawing=on \
             --set cliamp.next drawing=on \
             --set cliamp.title drawing=on \
             --set cliamp.lyric drawing=on \
             --set cliamp.group drawing=on
}

# Soften lyric line changes: fade the text in over ~200ms over $GREY RGB.
fade_lyric() {
  local text="$1"
  local rgb="${GREY#0x??}"
  if [ -z "$text" ]; then
    sketchybar --set cliamp.lyric drawing=off
    return
  fi
  (
    sketchybar --set cliamp.lyric drawing=on label="$text" label.color="0x22${rgb}"
    for alpha in 0x55 0x88 0xbb 0xff; do
      sketchybar --set cliamp.lyric label.color="${alpha}${rgb}"
      sleep 0.04
    done
  ) >/dev/null 2>&1 &
}

if [ "$1" = "prev" ] || [ "$1" = "next" ] || [ "$1" = "toggle" ]; then
  cliamp "$1" >/dev/null 2>&1
fi

JSON=$(cliamp status --json 2>/dev/null) || {
  hide
  exit 0
}

OK=$(printf '%s' "$JSON" | jq -r '.ok // false')
IFS=$'\x1f' read -r TITLE ARTIST STATE POS TRACK_ID < <(
  printf '%s' "$JSON" | jq -r '
    [
      .track.title // "",
      .track.artist // "",
      .state // "",
      ((.position // 0) | tostring),
      (.track.path // ((.track.artist // "") + " — " + (.track.title // "")))
    ] | join("\u001f")
  '
)

if [ "$OK" != "true" ] || [ -z "$TITLE" ]; then
  hide
  exit 0
fi

LABEL="$TITLE"
[ -n "$ARTIST" ] && LABEL="$ARTIST — $TITLE"

mkdir -p "$CACHE_DIR"
if [ "$(cat "$CACHE_KEY" 2>/dev/null)" != "$TRACK_ID" ]; then
  printf '%s' "$TRACK_ID" >"$CACHE_KEY"
  printf '[]' >"$CACHE_LYRICS"
  nohup /bin/bash -c '
    set -o pipefail
    lyrics_file="$1"
    key_file="$2"
    expected_track="$3"
    tmp="${lyrics_file}.$$"
    if /opt/homebrew/bin/cliamp remote call lyrics --wait --params "{}" 2>/dev/null \
      | /opt/homebrew/bin/jq -c ".job.result.lyrics // []" >"$tmp" \
      && [ -s "$tmp" ] \
      && [ "$(cat "$key_file" 2>/dev/null)" = "$expected_track" ]; then
      mv "$tmp" "$lyrics_file"
    else
      rm -f "$tmp"
    fi
  ' _ "$CACHE_LYRICS" "$CACHE_KEY" "$TRACK_ID" >/dev/null 2>&1 &
fi

LYRIC=$(jq -r --argjson pos "${POS:-0}" '
  [ .[] | select((.start // -1) <= $pos and (.text // "") != "") ] | last | .text // ""
' "$CACHE_LYRICS" 2>/dev/null)

if [ "$STATE" = "playing" ]; then
  snapshot=$'playing\x1f'"$LABEL"$'\x1f'"${LYRIC:- }"
else
  snapshot=$'idle\x1f'"$LABEL"
fi
previous="$(cat "$CACHE_STATE" 2>/dev/null || true)"
if [ "$previous" = "$snapshot" ]; then
  exit 0
fi
printf '%s' "$snapshot" >"$CACHE_STATE"

if [ "$STATE" = "playing" ]; then
  [ "${previous%%$'\x1f'*}" = "playing" ] || show
  # With a lyric line below, lift the title to make room; otherwise keep it
  # vertically centered in the bar.
  if [ -n "$LYRIC" ]; then title_dy=4; else title_dy=0; fi
  sketchybar --set cliamp.play icon="$PAUSE" icon.color="$GREEN" \
             --set cliamp.title label="$LABEL" y_offset=0 label.y_offset="$title_dy"
  fade_lyric "$LYRIC"
else
  sketchybar --set cliamp.prev drawing=on \
             --set cliamp.play drawing=on icon="$PLAY" icon.color="$WHITE" \
             --set cliamp.next drawing=on \
             --set cliamp.title drawing=on label="$LABEL" y_offset=0 label.y_offset=0 \
             --set cliamp.lyric drawing=off \
             --set cliamp.group drawing=on
fi
