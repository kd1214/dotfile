#!/bin/bash

cpu_graph_padding_right=16
cpu_overlay_padding=$((-USAGE_GRAPH_WIDTH - PADDINGS))

cpu_top=(
  label.font="$USAGE_TOP_FONT"
  label="CPU"
  label.y_offset=7
  label.width=$USAGE_GRAPH_WIDTH
  label.align=right
  label.padding_left=0
  label.padding_right=2
  padding_right=$cpu_overlay_padding
  width=0
  icon.drawing=off
  click_script="$ACTIVITY_MONITOR_CLICK_SCRIPT"
)

cpu_percent=(
  label.font="$USAGE_PERCENT_FONT"
  label="0%"
  label.y_offset=-5
  label.width=$USAGE_GRAPH_WIDTH
  label.align=right
  label.padding_left=0
  label.padding_right=2
  padding_right=$cpu_overlay_padding
  width=0
  icon.drawing=off
  click_script="$ACTIVITY_MONITOR_CLICK_SCRIPT"
  script="$PLUGIN_DIR/stats.sh"
  update_freq=4
  updates=on
)

cpu_graph=(
  graph.color=$USAGE_GRAPH_COLOR
  padding_right=$cpu_graph_padding_right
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

sketchybar --add graph cpu.graph right "$USAGE_GRAPH_WIDTH" \
  --set cpu.graph "${cpu_graph[@]}" \
  --add item cpu.top right \
  --set cpu.top "${cpu_top[@]}" \
  --add item cpu.percent right \
  --set cpu.percent "${cpu_percent[@]}" \
  --subscribe cpu.percent system_woke
