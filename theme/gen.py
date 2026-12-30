#!/usr/bin/env python3
"""Generate every tool's dual-mode color files from theme/palettes/.

Usage:
  python3 theme/gen.py          # regenerate all dark + light targets
  python3 theme/gen.py --list   # list available palettes

Each generated file carries a "GENERATED" header. Edit the palette,
run this script (or `just theme`), then commit the diff.
"""
import glob
import json
import os
import re
import sys
import tomllib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PALETTES_DIR = os.path.join(ROOT, "theme", "palettes")

HEADER = "# GENERATED from theme/palettes/ — edit the palette, run: python3 theme/gen.py\n"


def list_palettes():
    return sorted(
        os.path.splitext(os.path.basename(f))[0]
        for f in glob.glob(os.path.join(PALETTES_DIR, "*.toml"))
    )


def load(theme):
    path = os.path.join(PALETTES_DIR, f"{theme}.toml")
    if not os.path.exists(path):
        sys.exit(f"Palette not found: {path}. Available: {list_palettes()}")
    with open(path, "rb") as f:
        return tomllib.load(f)


def argb(hex_color, alpha="ff"):
    """#rrggbb -> 0xAARRGGBB (sketchybar / borders format)."""
    return f"0x{alpha}{hex_color.lstrip('#')}"


def ansi_rgb_fg(hex_color):
    """#rrggbb -> 38;2;R;G;B (JQ_COLORS truecolor foreground)."""
    h = hex_color.lstrip("#")
    return f"38;2;{int(h[0:2], 16)};{int(h[2:4], 16)};{int(h[4:6], 16)}"


def rgba(hex_color, alpha="FF"):
    """#rrggbb -> #RRGGBBAA (Zed theme format)."""
    return f"#{hex_color.lstrip('#').upper()}{alpha.upper()}"


# ── target generators ──────────────────────────────────────────────────


def gen_colors_sh(p):
    a, s, n, u = p["ansi"], p["syntax"], p["neutral"], p["ui"]
    lines = [
        "#!/bin/bash",
        HEADER.rstrip("\n"),
        "export TRANSPARENT=0x00000000",
        f"export WHITE={argb(p['core']['fg'])}",
        f"export GREY={argb(n['400'])}",
        f"export RED={argb(a['red'])}",
        f"export GREEN={argb(a['green'])}",
        f"export BLUE={argb(a['cyan'])}",
        f"export YELLOW={argb(a['yellow'])}",
        f"export ORANGE={argb(s['number'])}",
        f"export MAGENTA={argb(a['magenta'])}",
        f"export PURPLE={argb(a['blue'])}",
        f"export BG1={argb(n['600'], '60')}",
        f"export BG2={argb(n['700'], '60')}",
        "export BATTERY_1=$GREEN",
        "export BATTERY_2=$YELLOW",
        "export BATTERY_3=$YELLOW",
        "export BATTERY_4=$ORANGE",
        "export BATTERY_5=$RED",
        f"export BAR_COLOR={argb(p['core']['bg'], 'cc')}",
        "export BAR_BORDER_COLOR=$BG2",
        "export BACKGROUND_1=$BG1",
        "export BACKGROUND_2=$BG2",
        f"export GRAPH_BORDER_COLOR={argb(u['scrollbar'])}",
        "export ICON_COLOR=$WHITE",
        "export LABEL_COLOR=$WHITE",
        "export POPUP_BORDER_COLOR=$BLUE",
    ]
    return "\n".join(lines) + "\n"


def gen_colors_dispatcher():
    return f"""#!/bin/bash
{HEADER.rstrip()}
_theme="$(cat "$HOME/.local/state/theme/current" 2>/dev/null || echo dark)"
if [ "$_theme" = "light" ] && [ -f "$CONFIG_DIR/colors-light.sh" ]; then
  source "$CONFIG_DIR/colors-light.sh"
else
  source "$CONFIG_DIR/colors-dark.sh"
fi
"""


def gen_mactop(p):
    a, s = p["ansi"], p["syntax"]
    d = {
        "foreground": s["comment"],
        "cpu": a["red"],
        "gpu": a["cyan"],
        "memory": a["green"],
        "ane": a["blue"],
        "bandwidth": a["magenta"],
        "network": s["number"],
        "power": p["ui"]["warn"],
        "thunderbolt": p["core"]["cursor"],
        "processList": s["comment"],
        "processListDim": "#7081d0",  # not in the palette; mactop-specific
        "processListSelected": p["core"]["bg"],
        "systemInfo": a["green"],
    }
    return json.dumps(d, indent=2) + "\n"


def gen_borders_color(p):
    return f"""#!/bin/bash
{HEADER.rstrip()}
BORDER_ACTIVE_COLOR={argb(p['core']['cursor'])}
"""


def gen_borders():
    return f"""#!/bin/bash
{HEADER.rstrip()}
set -euo pipefail
_theme="$(cat "$HOME/.local/state/theme/current" 2>/dev/null || echo dark)"
if [ "$_theme" = "light" ] && [ -f "$HOME/.config/borders/colors-light.sh" ]; then
  source "$HOME/.config/borders/colors-light.sh"
else
  source "$HOME/.config/borders/colors-dark.sh"
fi
options=(
    "style=round"
    "hidpi=on"
    "active_color=${{BORDER_ACTIVE_COLOR:-0xfff94dff}}"
    "inactive_color=0x00000000"
    "width=8.0"
)
exec borders "${{options[@]}}"
"""


def gen_yazi_theme_router():
    return f"""{HEADER}[flavor]
dark = "eldritch-dark"
light = "eldritch-light"
"""


def gen_yazi(p):
    a, n, c = p["ansi"], p["neutral"], p["core"]
    return f"""{HEADER}# Transparent overall background, so the panel sits on the terminal.
[mgr]
cwd = {{ fg = "{a['cyan']}", bold = true }}
find_keyword = {{ fg = "{c['cursor']}", bold = true }}
find_position = {{ fg = "{a['blue']}", bold = true }}
marker_copied = {{ fg = "{a['green']}", bg = "{a['green']}" }}
marker_cut = {{ fg = "{a['red']}", bg = "{a['red']}" }}
marker_marked = {{ fg = "{a['cyan']}", bg = "{a['cyan']}" }}
marker_selected = {{ fg = "{a['yellow']}", bg = "{a['yellow']}" }}
count_copied = {{ fg = "{c['bg']}", bg = "{a['green']}" }}
count_cut = {{ fg = "{c['bg']}", bg = "{a['red']}" }}
count_selected = {{ fg = "{c['bg']}", bg = "{a['yellow']}" }}
border_style = {{ fg = "{n['600']}" }}
[tabs]
active = {{ fg = "{c['bg']}", bg = "{a['green']}", bold = true }}
inactive = {{ fg = "{n['400']}", bg = "{n['700']}" }}
[mode]
normal_main = {{ fg = "{c['bg']}", bg = "{a['green']}", bold = true }}
normal_alt = {{ fg = "{a['green']}", bg = "{n['700']}" }}
select_main = {{ fg = "{c['bg']}", bg = "{c['cursor']}", bold = true }}
select_alt = {{ fg = "{c['cursor']}", bg = "{n['700']}" }}
unset_main = {{ fg = "{c['bg']}", bg = "{a['red']}", bold = true }}
unset_alt = {{ fg = "{a['red']}", bg = "{n['700']}" }}
[filetype]
rules = [
    {{ url = "*/", fg = "{a['cyan']}" }},
    {{ url = "*", fg = "{n['400']}" }},
]
"""


def gen_starship(p):
    a = p["ansi"]
    return f"""{HEADER}# Prompt shape from the palette. Colors are the active theme.
format = \"\"\"
$hostname\\
$time\\
$directory\\
$git_branch\\
$git_status\\
$character
\"\"\"
[character]
success_symbol = '[❯❯❯❯](bold {a['green']})'
error_symbol = '[XXXX](bold {a['red']})'
vicmd_symbol = '[❮❮❮❮](bold {a['magenta']})'
[battery]
disabled = true
[gcloud]
disabled = true
[time]
style = 'bold {a['blue']}'
disabled = false
format = '[ $time ]($style) '
time_format = '%y/%m/%d'
[kubernetes]
disabled = true
[username]
disabled = true
[hostname]
ssh_only = true
format = '[$hostname](bold {a['green']}) '
[directory]
style = 'bold {a['cyan']}'
truncation_length = 3
truncate_to_repo = true
format = '[$path]($style) '
[git_branch]
style = 'bold {a['yellow']}'
format = '[$symbol$branch]($style) '
[git_status]
style = 'bold {a['red']}'
format = '([$all_status$ahead_behind]($style))'
[ruby]
detect_variables = []
detect_files = ['Gemfile', '.ruby-version']
"""


def gen_lazygit_theme_block(p):
    """Returns the YAML theme block for lazygit's config.yml."""
    a, n = p["ansi"], p["neutral"]
    entries = [
        ("activeBorderColor", [a["green"], "bold"]),
        ("inactiveBorderColor", [n["600"]]),
        ("searchingActiveBorderColor", [a["yellow"], "bold"]),
        ("optionsTextColor", [a["cyan"]]),
        ("selectedLineBgColor", [n["600"]]),
        ("inactiveViewSelectedLineBgColor", [n["700"]]),
        ("cherryPickedCommitFgColor", [a["green"]]),
        ("cherryPickedCommitBgColor", [n["700"]]),
        ("markedBaseCommitFgColor", [a["cyan"]]),
        ("markedBaseCommitBgColor", [n["700"]]),
        ("unstagedChangesColor", [a["red"]]),
        ("defaultFgColor", [p["core"]["fg"]]),
    ]
    lines = []
    for key, vals in entries:
        lines.append(f"    {key}:")
        for v in vals:
            lines.append(f"      - \"{v}\"")
    return "\n".join(lines)


def replace_in_file(path, marker, replacement):
    """Replace an indented YAML/text block starting at marker (only deeper-indented children)."""
    with open(path) as f:
        src = f.read()
    indent = len(marker) - len(marker.lstrip(" "))
    pattern = re.escape(marker) + rf"(?:\n[ ]{{{indent + 1},}}[^\n]*)*"
    new, count = re.subn(pattern, lambda _: replacement, src, count=1)
    if count == 0:
        raise ValueError(f"Marker {marker!r} not found in {path}")
    if new != src:
        with open(path, "w") as f:
            f.write(new)


def gen_lazygit_theme_file(p):
    return f"""{HEADER}gui:
  theme:
{gen_lazygit_theme_block(p)}
"""


# ── nvim palette module ──────────────────────────────────────────────


def gen_nvim_palette(p):
    a, s, c, h = p["ansi"], p["syntax"], p["core"], p["headings"]
    mode = p.get("meta", {}).get("mode", "dark")
    entries = [
        ("mode", mode),
        ("pink", a["magenta"]),
        ("green", a["green"]),
        ("cyan", a["cyan"]),
        ("purple", a["blue"]),
        ("yellow", a["yellow"]),
        ("orange", s["macro"]),
        ("codeblock", p["ui"]["codeblock"]),
        ("scrollbar", p["ui"]["scrollbar"]),
        ("red", s["number"]),
        ("comment", s["comment"]),
        ("bg", c["bg"]),
        ("error", a["red"]),
        ("warn", p["ui"]["warn"]),
        ("cursorline", c["cursorline"]),
        ("fg", c["fg"]),
        ("selection", c["selection"]),
        ("status", c["status"]),
        ("h1", h["1"]),
        ("h2", h["2"]),
        ("h3", h["3"]),
        ("h4", h["4"]),
        ("h5", h["5"]),
        ("h6", h["6"]),
        ("cursor", c["cursor"]),
        ("heading_fg", h["fg"]),
        ("neutral_600", p["neutral"]["600"]),
        ("neutral_700", p["neutral"]["700"]),
    ]
    lines = [
        "-- GENERATED from theme/palettes/ — edit the palette, run: python3 theme/gen.py",
        "return {",
    ]
    for name, val in entries:
        lines.append(f'  {name} = "{val}",')
    lines.append("}")
    return "\n".join(lines) + "\n"


def gen_nvim_palette_dispatcher():
    return """-- GENERATED from theme/palettes/ — reads ~/.local/state/theme/current dynamically.
local state_file = vim.fn.expand("~/.local/state/theme/current")
local mode = "dark"
local f = io.open(state_file, "r")
if f then
  local val = f:read("*l")
  f:close()
  if val == "light" then
    mode = "light"
  end
end
package.loaded["sethy.palette_dark"] = nil
package.loaded["sethy.palette_light"] = nil
return require("sethy.palette_" .. mode)
"""


def gen_agy(p):
    """Generate native Antigravity CLI (agy) JSON theme (23 UI colors + 13 syntax tokens)."""
    a, s, c, u, n, h = p["ansi"], p["syntax"], p["core"], p["ui"], p["neutral"], p["headings"]
    meta = p.get("meta", {})
    mode = meta.get("mode", "dark")
    is_light = mode == "light"
    d = {
        "name": "Eldritch",
        "base": "light" if is_light else "dark",
        "light": is_light,
        "paintScreen": False,
        "cursor": c["cursor"],
        "colors": {
            "bg": c["bg"],
            "fg": c["fg"],
            "accent": a["green"],
            "border": u["border"],
            "userFg": a["cyan"],
            "agentFg": a["green"],
            "addFg": a["green"],
            "addBg": "#d6f0e2" if is_light else "#0e2e22",
            "addWordBg": "#b3e5cb" if is_light else "#164d36",
            "removeFg": a["red"],
            "removeBg": "#f7dde1" if is_light else "#2e1618",
            "removeWordBg": "#f0bcc4" if is_light else "#541f24",
            "lineNumFg": n["500"],
            "toolFg": a["blue"],
            "taskFg": a["magenta"],
            "errorFg": a["red"],
            "warningFg": u["warn"],
            "linkFg": a["cyan"],
            "mutedFg": n["400"],
            "dimFg": n["500"],
            "hoverBg": c["cursorline"],
            "searchBg": h["1"],
            "searchActiveBg": h["4"],
        },
        "code": {
            "keyword": s["keyword"],
            "string": s["string"],
            "comment": s["comment"],
            "number": s["number"],
            "type": s["type"],
            "func": s["function"],
            "atom": s["constant"],
            "variable": s["variable"],
            "builtin": a["blue"],
            "operator": s["operator"],
            "meta": s["macro"],
            "property": n["300"],
            "tag": a["blue"],
        },
    }
    return json.dumps(d, indent=2) + "\n"


def gen_zsh_theme(p):
    """Generate Zsh theme env (JQ_COLORS, FZF, Starship, Lazygit) for one variant."""
    a, c, u, n = p["ansi"], p["core"], p["ui"], p["neutral"]
    mode = p.get("meta", {}).get("mode", "dark")
    jq_parts = [
        ansi_rgb_fg(n["400"]),   # null
        ansi_rgb_fg(a["red"]),   # false
        ansi_rgb_fg(a["green"]), # true
        ansi_rgb_fg(a["red"]),   # numbers
        ansi_rgb_fg(u["warn"]),  # strings
        ansi_rgb_fg(a["cyan"]),  # arrays
        ansi_rgb_fg(c["fg"]),    # objects
        ansi_rgb_fg(a["blue"]),  # keys
    ]
    bat_theme = "GitHub" if mode == "light" else "eldritch-dark"
    return f"""{HEADER}export THEME_VARIANT="{mode}"
export BAT_THEME="{bat_theme}"
export STARSHIP_CONFIG="$HOME/.config/starship/starship-{mode}.toml"
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml,$HOME/.config/lazygit/theme-{mode}.yml"
# jq colors for `curl -s URL | jq` (null, false, true, numbers, strings, arrays, objects, keys).
export JQ_COLORS="{":".join(jq_parts)}"
export FZF_THEME_OPTS="\\
--color=bg:{c['bg']},bg+:{c['cursorline']},fg:{c['fg']},fg+:{c['fg']},hl:{a['green']},hl+:{a['cyan']} \\
--color=info:{n['400']},prompt:{a['green']},pointer:{c['cursor']},marker:{a['green']},spinner:{c['cursor']} \\
--color=header:{a['blue']},border:{u['border']},gutter:{c['bg']},query:{c['fg']},separator:{u['scrollbar']}"
export FZF_DEFAULT_OPTS="--height=90% --reverse --border=rounded --padding=1 --bind=ctrl-j:down,ctrl-k:up $FZF_THEME_OPTS"
"""


def gen_delta_theme(p):
    """Generate git-delta palette colors included by git/.gitconfig."""
    a, c, u, n = p["ansi"], p["core"], p["ui"], p["neutral"]
    is_light = p.get("meta", {}).get("mode") == "light"
    if is_light:
        light_flag = "true"
        syntax_theme = "GitHub"
        plus_style = 'syntax "#d6f0e2"'
        minus_style = 'syntax "#f7dde1"'
        plus_emph = 'syntax "#a9dfc2"'
        minus_emph = 'syntax "#efbac2"'
    else:
        light_flag = "false"
        syntax_theme = "eldritch-dark"
        plus_style = 'syntax "#07341e"'
        minus_style = 'syntax "#380e12"'
        plus_emph = 'syntax "#0b5230"'
        minus_emph = 'syntax "#54191e"'
    return f"""{HEADER}[delta]
  light = {light_flag}
  syntax-theme = {syntax_theme}
  plus-style = {plus_style}
  minus-style = {minus_style}
  plus-emph-style = {plus_emph}
  minus-emph-style = {minus_emph}
  line-numbers-minus-style = "{a['red']}"
  line-numbers-plus-style = "{a['green']}"
  line-numbers-left-style = "{n['500']}"
  hunk-header-style = "{a['cyan']}" "{c['cursorline']}"
  hunk-header-decoration-style = "{a['cyan']}" ul
  file-style = "{a['magenta']}" ul
  commit-style = "{a['yellow']}" bold
"""


def gen_zed_theme_entry(p):
    """Generate one Zed theme variant entry from a palette."""
    a, s, c, u, n, h = p["ansi"], p["syntax"], p["core"], p["ui"], p["neutral"], p["headings"]
    meta = p.get("meta", {})
    mode = meta.get("mode", "dark")
    label = meta.get("label", "Eldritch Dark")
    is_light = mode == "light"
    subtle = u.get("surface_subtle", u["codeblock"])
    hover_alpha = "#0000000F" if is_light else "#FFFFFF14"
    wrap_guide = "#0000000D" if is_light else "#FFFFFF0D"
    wrap_active = "#0000001A" if is_light else "#FFFFFF1A"
    thumb = "#00000026" if is_light else "#FFFFFF33"
    thumb_hover = "#0000003B" if is_light else "#FFFFFF44"
    return {
        "name": label,
        "appearance": mode,
        "style": {
                    "border": rgba(u["border"]),
                    "border.variant": rgba(subtle),
                    "border.focused": rgba(a["green"]),
                    "border.selected": rgba(a["green"]),
                    "border.transparent": "#00000000",
                    "border.disabled": rgba(subtle),
                    "elevated_surface.background": rgba(c["status"]),
                    "surface.background": rgba(c["bg"]),
                    "background": rgba(c["bg"]),
                    "element.background": rgba(subtle),
                    "element.hover": rgba(u["border"]),
                    "element.active": rgba(u["border"]),
                    "element.selected": rgba(u["border"]),
                    "element.disabled": rgba(c["status"]),
                    "drop_target.background": rgba(a["green"], "66"),
                    "ghost_element.background": "#00000000",
                    "ghost_element.hover": hover_alpha,
                    "ghost_element.active": rgba(u["border"]),
                    "ghost_element.selected": rgba(u["border"]),
                    "ghost_element.disabled": rgba(c["status"]),
                    "text": rgba(c["fg"]),
                    "text.muted": rgba(s["comment"]),
                    "text.placeholder": rgba(u["scrollbar"]),
                    "text.disabled": rgba(u["scrollbar"]),
                    "text.accent": rgba(a["green"]),
                    "icon": rgba(c["fg"]),
                    "icon.muted": rgba(s["comment"]),
                    "icon.disabled": rgba(u["scrollbar"]),
                    "icon.placeholder": rgba(s["comment"]),
                    "icon.accent": rgba(a["green"]),
                    "status_bar.background": rgba(c["bg"]),
                    "title_bar.background": rgba(c["bg"]),
                    "title_bar.inactive_background": rgba(c["bg"]),
                    "toolbar.background": rgba(c["bg"]),
                    "tab_bar.background": rgba(c["bg"]),
                    "tab.inactive_background": rgba(c["bg"]),
                    "tab.active_background": rgba(c["status"]),
                    "search.match_background": rgba(u["warn"], "44"),
                    "search.active_match_background": rgba(a["magenta"], "66"),
                    "panel.background": rgba(c["bg"]),
                    "panel.focused_border": rgba(a["green"]),
                    "pane.focused_border": rgba(a["green"]),
                    "scrollbar.thumb.background": thumb,
                    "scrollbar.thumb.hover_background": thumb_hover,
                    "scrollbar.thumb.border": "#00000000",
                    "scrollbar.track.background": "#00000000",
                    "scrollbar.track.border": "#00000000",
                    "editor.foreground": rgba(c["fg"]),
                    "editor.background": rgba(c["bg"]),
                    "editor.gutter.background": rgba(c["bg"]),
                    "editor.subheader.background": rgba(c["bg"]),
                    "editor.active_line.background": rgba(c["cursorline"], "55"),
                    "editor.highlighted_line.background": rgba(u["codeblock"]),
                    "editor.line_number": rgba(n["500"] if is_light else c["selection"]),
                    "editor.active_line_number": rgba(a["green"]),
                    "editor.hover_line_number": rgba(n["400"] if is_light else c["selection"]),
                    "editor.invisible": rgba(u["scrollbar"]),
                    "editor.indent_guide": rgba(u["scrollbar"]),
                    "editor.indent_guide_active": rgba(a["cyan"]),
                    "editor.wrap_guide": wrap_guide,
                    "editor.active_wrap_guide": wrap_active,
                    "editor.document_highlight.read_background": rgba(a["cyan"], "22"),
                    "editor.document_highlight.write_background": rgba(c["cursor"], "33"),
                    "terminal.background": rgba(c["bg"]),
                    "terminal.foreground": rgba(c["fg"]),
                    "terminal.bright_foreground": rgba(c["fg"]),
                    "terminal.dim_foreground": rgba(s["comment"]),
                    "terminal.ansi.black": rgba(a["black"]),
                    "terminal.ansi.bright_black": rgba(a["bright_black"]),
                    "terminal.ansi.dim_black": rgba(u["codeblock"]),
                    "terminal.ansi.red": rgba(a["red"]),
                    "terminal.ansi.bright_red": rgba(a["red"]),
                    "terminal.ansi.dim_red": rgba(a["red"]),
                    "terminal.ansi.green": rgba(a["green"]),
                    "terminal.ansi.bright_green": rgba(a["green"]),
                    "terminal.ansi.dim_green": rgba(a["green"]),
                    "terminal.ansi.yellow": rgba(a["yellow"]),
                    "terminal.ansi.bright_yellow": rgba(a["yellow"]),
                    "terminal.ansi.dim_yellow": rgba(a["yellow"]),
                    "terminal.ansi.blue": rgba(a["blue"]),
                    "terminal.ansi.bright_blue": rgba(a["blue"]),
                    "terminal.ansi.dim_blue": rgba(a["blue"]),
                    "terminal.ansi.magenta": rgba(a["magenta"]),
                    "terminal.ansi.bright_magenta": rgba(a["magenta"]),
                    "terminal.ansi.dim_magenta": rgba(a["magenta"]),
                    "terminal.ansi.cyan": rgba(a["cyan"]),
                    "terminal.ansi.bright_cyan": rgba(a["cyan"]),
                    "terminal.ansi.dim_cyan": rgba(a["cyan"]),
                    "terminal.ansi.white": rgba(a["white"]),
                    "terminal.ansi.bright_white": rgba(a["white"]),
                    "terminal.ansi.dim_white": rgba(s["comment"]),
                    "link_text.hover": rgba(a["cyan"]),
                    "version_control.added": rgba(a["green"]),
                    "version_control.modified": rgba(a["cyan"]),
                    "version_control.word_added": rgba(a["green"], "33"),
                    "version_control.word_deleted": rgba(a["red"], "33"),
                    "version_control.deleted": rgba(a["red"]),
                    "conflict": rgba(u["warn"]),
                    "conflict.background": rgba(u["warn"], "1A"),
                    "conflict.border": rgba(h["5"]),
                    "created": rgba(a["green"]),
                    "created.background": rgba(a["green"], "14"),
                    "created.border": rgba(h["2"]),
                    "deleted": rgba(a["red"]),
                    "deleted.background": rgba(a["red"], "14"),
                    "deleted.border": rgba(h["4"]),
                    "error": rgba(a["red"]),
                    "error.background": rgba(a["red"], "1A"),
                    "error.border": rgba(h["4"]),
                    "hidden": rgba(u["scrollbar"]),
                    "hidden.background": rgba(u["scrollbar"], "1A"),
                    "hidden.border": rgba(u["border"]),
                    "hint": rgba(a["green"]),
                    "hint.background": rgba(a["green"], "1A"),
                    "hint.border": rgba(h["2"]),
                    "ignored": rgba(u["scrollbar"]),
                    "ignored.background": rgba(u["scrollbar"], "1A"),
                    "ignored.border": rgba(u["border"]),
                    "info": rgba(a["cyan"]),
                    "info.background": rgba(a["cyan"], "1A"),
                    "info.border": rgba(h["3"]),
                    "modified": rgba(a["cyan"]),
                    "modified.background": rgba(a["cyan"], "1A"),
                    "modified.border": rgba(h["3"]),
                    "predictive": rgba(u["scrollbar"]),
                    "predictive.background": rgba(u["scrollbar"], "1A"),
                    "predictive.border": rgba(u["border"]),
                    "renamed": rgba(a["blue"]),
                    "renamed.background": rgba(a["blue"], "1A"),
                    "renamed.border": rgba(h["1"]),
                    "success": rgba(a["green"]),
                    "success.background": rgba(a["green"], "1A"),
                    "success.border": rgba(h["2"]),
                    "unreachable": rgba(s["comment"]),
                    "unreachable.background": rgba(s["comment"], "1A"),
                    "unreachable.border": rgba(u["border"]),
                    "warning": rgba(u["warn"]),
                    "warning.background": rgba(u["warn"], "1A"),
                    "warning.border": rgba(h["5"]),
                    "accents": [
                        rgba(a["green"]),
                        rgba(a["cyan"]),
                        rgba(a["magenta"]),
                        rgba(a["blue"]),
                        rgba(u["warn"]),
                        rgba(a["red"]),
                        rgba(s["number"]),
                    ],
                    "players": [
                        {
                            "cursor": rgba(c["cursor"]),
                            "background": rgba(c["cursor"]),
                            "selection": rgba(c["selection"], "44"),
                        },
                        {
                            "cursor": rgba(a["green"]),
                            "background": rgba(a["green"]),
                            "selection": rgba(a["green"], "3D"),
                        },
                        {
                            "cursor": rgba(a["cyan"]),
                            "background": rgba(a["cyan"]),
                            "selection": rgba(a["cyan"], "3D"),
                        },
                        {
                            "cursor": rgba(a["blue"]),
                            "background": rgba(a["blue"]),
                            "selection": rgba(a["blue"], "3D"),
                        },
                        {
                            "cursor": rgba(a["magenta"]),
                            "background": rgba(a["magenta"]),
                            "selection": rgba(a["magenta"], "3D"),
                        },
                        {
                            "cursor": rgba(a["red"]),
                            "background": rgba(a["red"]),
                            "selection": rgba(a["red"], "3D"),
                        },
                        {
                            "cursor": rgba(u["warn"]),
                            "background": rgba(u["warn"]),
                            "selection": rgba(u["warn"], "3D"),
                        },
                        {
                            "cursor": rgba(s["number"]),
                            "background": rgba(s["number"]),
                            "selection": rgba(s["number"], "3D"),
                        },
                    ],
                    "syntax": {
                        "attribute": {"color": rgba(a["cyan"])},
                        "boolean": {"color": rgba(s["constant"])},
                        "comment": {"color": rgba(s["comment"]), "font_style": "italic"},
                        "comment.doc": {"color": rgba(s["comment"]), "font_style": "italic"},
                        "constant": {"color": rgba(s["constant"])},
                        "constructor": {"color": rgba(s["function"])},
                        "embedded": {"color": rgba(a["magenta"])},
                        "emphasis": {"color": rgba(c["fg"]), "font_style": "italic"},
                        "emphasis.strong": {"color": rgba(c["cursor"]), "font_weight": 700},
                        "enum": {"color": rgba(s["type"])},
                        "function": {"color": rgba(s["function"])},
                        "hint": {"color": rgba(s["comment"], "CC"), "font_style": "italic"},
                        "keyword": {"color": rgba(s["keyword"]), "font_style": "italic"},
                        "label": {"color": rgba(a["cyan"])},
                        "link_text": {"color": rgba(a["cyan"])},
                        "link_uri": {"color": rgba(s["comment"])},
                        "namespace": {"color": rgba(s["type"])},
                        "number": {"color": rgba(s["number"])},
                        "operator": {"color": rgba(s["operator"])},
                        "predictive": {"color": rgba(u["scrollbar"]), "font_style": "italic"},
                        "preproc": {"color": rgba(s["macro"])},
                        "primary": {"color": rgba(c["fg"])},
                        "property": {"color": rgba(a["blue"])},
                        "punctuation": {"color": rgba(a["cyan"])},
                        "punctuation.bracket": {"color": rgba(s["comment"])},
                        "punctuation.delimiter": {"color": rgba(a["cyan"])},
                        "punctuation.list_marker": {"color": rgba(s["number"])},
                        "punctuation.markup": {"color": rgba(a["magenta"])},
                        "punctuation.special": {"color": rgba(a["cyan"])},
                        "selector": {"color": rgba(a["green"])},
                        "selector.pseudo": {"color": rgba(a["cyan"])},
                        "string": {"color": rgba(s["string"])},
                        "string.doc": {"color": rgba(s["comment"]), "font_style": "italic"},
                        "string.escape": {"color": rgba(a["magenta"])},
                        "string.regex": {"color": rgba(a["cyan"])},
                        "string.special": {"color": rgba(a["cyan"])},
                        "string.special.symbol": {"color": rgba(a["blue"])},
                        "tag": {"color": rgba(a["cyan"])},
                        "text.literal": {"color": rgba(a["magenta"])},
                        "title": {"color": rgba(a["blue"]), "font_weight": 700},
                        "type": {"color": rgba(s["type"])},
                        "variable": {"color": rgba(s["variable"])},
                        "variable.parameter": {"color": rgba(a["blue"])},
                        "variable.special": {"color": rgba(s["number"])},
                        "variant": {"color": rgba(s["constant"])},
                        "diff.plus": {"color": rgba(a["green"])},
                        "diff.minus": {"color": rgba(a["red"])},
                    },
                },
    }


def gen_zed_theme_family():
    """Bundle all eldritch palettes into one Zed theme file (Dark + Light)."""
    themes = [gen_zed_theme_entry(load(name)) for name in list_palettes()]
    d = {
        "$schema": "https://zed.dev/schema/themes/v0.2.0.json",
        "name": "Eldritch",
        "author": "GENERATED from theme/palettes/ — edit the palette, run: python3 theme/gen.py",
        "themes": themes,
    }
    return json.dumps(d, indent=2) + "\n"


def gen_rex_theme(p):
    """Generate a Ghostty-format theme file for Rex's Import Theme dialog."""
    a, c, u = p["ansi"], p["core"], p["ui"]
    is_light = p.get("meta", {}).get("mode") == "light"
    sel_fg = c["fg"] if is_light else c["bg"]
    ansi = [
        a["black"], a["red"], a["green"], a["yellow"],
        a["blue"], a["magenta"], a["cyan"], a["white"],
        a["bright_black"], a["red"], a["green"], u["warn"],
        a["blue"], a["magenta"], a["cyan"], c["fg"],
    ]
    lines = [
        f"background = {c['bg']}",
        f"foreground = {c['fg']}",
        f"cursor-color = {c['cursor']}",
        f"cursor-text = {sel_fg}",
        f"selection-background = {c['selection']}",
        f"selection-foreground = {sel_fg}",
    ]
    for i, col in enumerate(ansi):
        lines.append(f"palette = {i}={col}")
    return "\n".join(lines) + "\n"


# ── main ────────────────────────────────────────────────────────────────


def write(path, content):
    full = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w") as f:
        f.write(content)
    print(f"  wrote {path} ({len(content)} bytes)")


def main():
    if "--list" in sys.argv:
        print("Available palettes:", ", ".join(list_palettes()))
        return
    palettes = list_palettes()
    print(f"Generating dual-mode targets from palettes: {', '.join(palettes)}")

    for name in palettes:
        p = load(name)
        mode = p.get("meta", {}).get("mode", "dark")
        write(f"sketchybar/.config/sketchybar/colors-{mode}.sh", gen_colors_sh(p))
        write(f"borders/.config/borders/colors-{mode}.sh", gen_borders_color(p))
        write(f"mactop/.mactop/theme-{mode}.json", gen_mactop(p))
        write(f"yazi/.config/yazi/flavors/{name}.yazi/flavor.toml", gen_yazi(p))
        write(f"starship/.config/starship/starship-{mode}.toml", gen_starship(p))
        write(f"nvim/.config/nvim/lua/sethy/palette_{mode}.lua", gen_nvim_palette(p))
        write(f"agy/.local/share/agy-themes/{name}.json", gen_agy(p))
        write(f"zsh/.config/zsh/theme-{mode}.zsh", gen_zsh_theme(p))
        write(f"git/.config/delta/theme-{mode}.gitconfig", gen_delta_theme(p))
        write(f"lazygit/.config/lazygit/theme-{mode}.yml", gen_lazygit_theme_file(p))
        write(f"rex/.config/rex/themes/{name}", gen_rex_theme(p))

    # Dynamic dispatchers / unified bundles (zero git dirty state on runtime switch)
    p_dark = load("eldritch-dark")
    write("sketchybar/.config/sketchybar/colors.sh", gen_colors_dispatcher())
    write("borders/.config/borders/bordersrc", gen_borders())
    write("yazi/.config/yazi/theme.toml", gen_yazi_theme_router())
    write("nvim/.config/nvim/lua/sethy/palette.lua", gen_nvim_palette_dispatcher())
    write("zed/.config/zed/themes/eldritch.json", gen_zed_theme_family())
    lazygit_cfg = os.path.join(ROOT, "lazygit/.config/lazygit/config.yml")
    replace_in_file(lazygit_cfg, "  theme:", "  theme:\n" + gen_lazygit_theme_block(p_dark))
    print("  updated lazygit/.config/lazygit/config.yml (default dark theme block)")
    print("Done. Review with `git diff` and commit.")


if __name__ == "__main__":
    main()
