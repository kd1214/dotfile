#!/bin/bash

# Lightweight native macOS CPU / RAM sampler.
# Runs every 4s from cpu.percent and updates both graphs in one IPC call.
source "$CONFIG_DIR/colors.sh"

usage_color() {
  local pct="$1"
  if ((pct > 85)); then
    printf '%s' "$RED"
  elif ((pct > 65)); then
    printf '%s' "$YELLOW"
  else
    printf '%s' "$WHITE"
  fi
}

# CPU busy % (normalized across logical cores)
ncpu=$(sysctl -n hw.ncpu 2>/dev/null || echo 1)
read -r cpu_pct cpu_frac < <(
  ps -A -o %cpu= 2>/dev/null | awk -v n="${ncpu:-1}" '
    { s += $1 }
    END {
      p = (n > 0) ? (s / n) : 0
      if (p > 100) p = 100
      if (p < 0) p = 0
      printf "%d %.4f", int(p + 0.5), p / 100
    }
  '
)
cpu_pct=${cpu_pct:-0}; cpu_frac=${cpu_frac:-0}

# RAM used % (active + wired + compressed, matching Activity Monitor) + swap GB
pagesize=$(sysctl -n hw.pagesize 2>/dev/null || echo 16384)
memtotal=$(sysctl -n hw.memsize 2>/dev/null || echo 1)
read -r ram_pct ram_frac < <(
  vm_stat 2>/dev/null | awk -v ps="$pagesize" -v total="$memtotal" '
    /Pages active:/ { a = $3 + 0 }
    /Pages wired down:/ { w = $4 + 0 }
    /Pages occupied by compressor:/ { c = $5 + 0 }
    END {
      used = (a + w + c) * ps
      p = (total > 0) ? (used * 100 / total) : 0
      if (p > 100) p = 100
      printf "%d %.4f", int(p + 0.5), p / 100
    }
  '
)
ram_pct=${ram_pct:-0}; ram_frac=${ram_frac:-0}

swap_label=$(sysctl -n vm.swapusage 2>/dev/null | awk '
  {
    for (i = 1; i <= NF; i++) {
      if ($i == "used" && $(i+1) == "=") {
        val = $(i+2)
        unit = substr(val, length(val))
        num = val + 0
        gb = (unit == "G") ? num : num / 1024
        if (gb < 0.05) print "R 0G"
        else if (gb >= 10) printf "R %.0fG", gb
        else printf "R %.1fG", gb
        exit
      }
    }
  }
')
swap_label=${swap_label:-"R 0G"}

sketchybar \
  --push cpu.graph "$cpu_frac" \
  --set cpu.percent label="${cpu_pct}%" label.color="$(usage_color "$cpu_pct")" \
  --push ram.graph "$ram_frac" \
  --set ram.top label="$swap_label" \
  --set ram.percent label="${ram_pct}%" label.color="$(usage_color "$ram_pct")"
