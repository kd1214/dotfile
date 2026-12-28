#!/bin/bash

rm -f "${HOME}/.cache/sketchybar/cliamp-bar.state"

cliamp_item=(
  label.drawing=off
  background.drawing=off
  icon.color="$WHITE"
  icon.font="$FONT:Regular:20.0"
  icon.y_offset=0
  icon.padding_left=6
  icon.padding_right=6
  y_offset=0
  drawing=off
)

sketchybar --add item cliamp.next q \
           --set cliamp.next "${cliamp_item[@]}" \
                 icon= \
                 click_script="$PLUGIN_DIR/cliamp.sh next" \
           --add item cliamp.play q \
           --set cliamp.play "${cliamp_item[@]}" \
                 icon= \
                 script="$PLUGIN_DIR/cliamp.sh" \
                 updates=on \
                 update_freq=1 \
                 click_script="$PLUGIN_DIR/cliamp.sh toggle" \
           --add item cliamp.prev q \
           --set cliamp.prev "${cliamp_item[@]}" \
                 icon= \
                 click_script="$PLUGIN_DIR/cliamp.sh prev" \
           --add item cliamp.title e \
           --set cliamp.title \
                 icon.drawing=off \
                 background.drawing=off \
                 padding_left=4 \
                 padding_right=0 \
                 label.color="$BLUE" \
                 label.font="$FONT:Regular:12.0" \
                 label.align=center \
                 label.width=140 \
                 label.max_chars=11 \
                 label.padding_left=0 \
                 label.padding_right=0 \
                 y_offset=0 \
                 label.y_offset=4 \
                 scroll_texts=off \
                 drawing=off \
                 script="$PLUGIN_DIR/cliamp.sh" \
           --add item cliamp.lyric e \
           --set cliamp.lyric \
                 icon.drawing=off \
                 background.drawing=off \
                 padding_left=-140 \
                 padding_right=4 \
                 label.color="$GREY" \
                 label.font="$FONT:Regular:10.0" \
                 label.align=center \
                 label.width=140 \
                 label.max_chars=13 \
                 label.padding_left=0 \
                 label.padding_right=0 \
                 y_offset=-8 \
                 scroll_texts=off \
                 drawing=off \
           --add bracket cliamp.group cliamp.prev cliamp.play cliamp.next cliamp.title cliamp.lyric \
           --set cliamp.group \
                 background.drawing=off \
                 drawing=off
