#!/bin/bash

ram_graph_padding_right=4
ram_overlay_padding=$((-USAGE_GRAPH_WIDTH - PADDINGS))

ram_top=(
  label.font="$USAGE_TOP_FONT"
  label="R 0G"
  label.y_offset=7
  label.width=$USAGE_GRAPH_WIDTH
  label.align=right
  label.padding_left=0
  label.padding_right=2
  padding_right=$ram_overlay_padding
  width=0
  icon.drawing=off
  click_script="$ACTIVITY_MONITOR_CLICK_SCRIPT"
)

ram_percent=(
  label.font="$USAGE_PERCENT_FONT"
  label="0%"
  label.y_offset=-5
  label.width=$USAGE_GRAPH_WIDTH
  label.align=right
  label.padding_left=0
  label.padding_right=2
  padding_right=$ram_overlay_padding
  width=0
  icon.drawing=off
  click_script="$ACTIVITY_MONITOR_CLICK_SCRIPT"
)

ram_graph=(
  graph.color=$USAGE_GRAPH_COLOR
  padding_right=$ram_graph_padding_right
  label.drawing=off
  icon.drawing=off
  click_script="$ACTIVITY_MONITOR_CLICK_SCRIPT"
  background.height=30
  background.drawing=on
  background.color=$TRANSPARENT
  background.border_width=1
  background.border_color=$USAGE_GRAPH_BORDER_COLOR
  background.corner_radius=0
  background.x_offset=1
)

sketchybar --add graph ram.graph right "$USAGE_GRAPH_WIDTH" \
  --set ram.graph "${ram_graph[@]}" \
  --add item ram.top right \
  --set ram.top "${ram_top[@]}" \
  --add item ram.percent right \
  --set ram.percent "${ram_percent[@]}"
