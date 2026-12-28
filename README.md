# dotfile

![dotfile preview](preview.jpg)

macOS dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/) — **AeroSpace**, **SketchyBar**, **Rex**, **Neovim**, **Zed**, and **Zsh** unified under a dual-mode **Eldritch Dark / Light** theme with zero-polling macOS appearance sync. Each top-level directory is a Stow package mirroring `$HOME`.

[中文](README.zh-CN.md)

## Structure

```text
dotfile/
├── install.sh      one-time macOS bootstrap
├── Brewfile        Homebrew formulae and casks
├── justfile        maintenance tasks (`just --list`)
├── KEYMAP.md       full Neovim / Zed keymap reference
├── zsh/            ~/.zshrc, ~/.zprofile, ~/.zshenv, ~/.config/zsh, ~/.local/bin/theme-switch
├── git/            ~/.gitconfig, ~/.config/delta (dark + light themes)
├── bat/            ~/.config/bat/themes (shared syntax theme for bat & delta)
├── lazygit/        ~/.config/lazygit
├── sheldon/        ~/.config/sheldon
├── nvim/           ~/.config/nvim
├── starship/       ~/.config/starship
├── opencode/       ~/.config/opencode
├── agy/            ~/.local/share/agy-themes (synced to ~/.gemini/antigravity-cli/themes)
├── rime/           ~/Library/Rime (Squirrel + Rime Ice config)
├── rex/            ~/.config/rex (keybinds + importable themes)
├── aerospace/      ~/.config/aerospace
├── karabiner/      ~/.config/karabiner
├── sketchybar/     ~/.config/sketchybar
├── borders/        ~/.config/borders
├── zed/            ~/.config/zed
├── fastfetch/      ~/.config/fastfetch
├── cliamp/         ~/.config/cliamp
├── yazi/           ~/.config/yazi
├── mactop/         ~/.mactop
└── theme/          (not a stow package; palette source, generator & appearance watcher)
```

## Install

```bash
git clone https://github.com/kd1214/dotfile.git ~/dotfile
chmod +x ~/dotfile/install.sh
/bin/bash ~/dotfile/install.sh
exec zsh
```

`install.sh` installs Xcode Command Line Tools and Homebrew if needed, runs `brew bundle`, stows every package with `--no-folding`, locks Sheldon plugins, compiles the SketchyBar helper, installs the zero-polling `appearance-watch` LaunchAgent, symlinks lazygit into macOS Application Support, rebuilds the `bat` theme cache, and applies macOS defaults.

To re-link packages only:

```bash
cd ~/dotfile
just stow
```

## Theme

Palettes live in `theme/palettes/eldritch-dark.toml` and `eldritch-light.toml`. After editing a palette, regenerate every tool target with:

```bash
just theme
```

Switch dark/light at runtime with `Alt+Shift+t` or `theme-switch [toggle|auto|dark|light|status]`. In `auto` mode, `appearance-watch` listens to macOS appearance changes with zero polling and live-updates Neovim (`SIGUSR1`), Zsh, Starship, Delta, Lazygit, SketchyBar, JankyBorders, mactop, and Antigravity CLI. Zed follows system appearance automatically; Rex themes are generated under `rex/.config/rex/themes/` for import in Rex Settings.

## Daily keys

Neovim and Zed share `Space` as leader. `Space f f` means press Space, then `f`, then `f`. A `+` means hold keys together.

### Windows (AeroSpace)

Apps auto-assign to workspaces: Zed on `0`, browsers on `1`, notes on `2`, chat on `3`, meetings/podcasts/mirroring on `4`, Rex on `9`.

| Action | Keys |
|--------|------|
| Focus left/down/up/right | `Alt+h` `j` `k` `l` |
| Move window | `Alt+Shift+h` `j` `k` `l` |
| Go to workspace 1–9, 0 | `Alt+1` … `Alt+9`, `Alt+0` |
| Send window to workspace | Add `Shift` to the above |
| Back to previous workspace | `Alt+Tab` |
| Send workspace to other monitor | `Alt+Shift+Tab` |
| Tiles / accordion / float toggle | `Alt+/`, `Alt+,`, `Alt+f` |
| Toggle dark/light theme | `Alt+Shift+t` |
| Resize mode | `Alt+Shift+r`, then `h` `j` `k` `l`, `-`/`=`, `b` to balance, `Esc`/`Enter` to leave |
| Service mode | `Alt+Shift+;`, then `r` flatten, `f` float, `Backspace` close others, `Alt+Shift+hjkl` join, `Esc` reload & leave |

Reload config with `aerospace reload-config` (or `Alt+Shift+;` then `Esc`).

### Timer (SketchyBar)

Click the stopwatch icon in the bar for the full menu, or press `Alt+t` for keyboard-only mode (`Esc` or `Enter` leaves it):

| Action | Key |
|--------|-----|
| 🍅 Pomodoro loop (25+5) | `p` |
| 🧠 Deep-work loop (52+17) | `d` |
| 🧍 Sit/stand loop (30+10, auto-stops after 20:00) | `w` |
| One-shot: 1 / 5 / 10 / 25 / 30 / 60 min | `1`–`6` |
| Stopwatch | `s` |
| Stop | `x` |
| Leave the mode | `Esc` or `Enter` |

Workflows cycle phases automatically with per-phase icons and sounds. The countdown turns magenta in the final minute; during the last 10 seconds the focused border glows magenta and the icon blinks, then `sync-border.sh` restores the normal dark/light border (or hides it on single-window workspaces).

CLI usage: `python3 ~/.config/sketchybar/plugins/timer.py timer <seconds>` or `... workflow pomodoro`.

### Rex

Rex is the terminal and multiplexer (`rex/.config/rex/init.lua`). The prefix is `Cmd+a` (leaves `Ctrl+a` untouched for readline). Select All moved to `Cmd+Shift+a`.

| Action | Keys |
|--------|------|
| Select All | `Cmd+Shift+a` |
| Quick terminal | `Cmd+s`, or `prefix` then `,` |
| Key hints / reload config | `prefix` then `?`, `Shift+r` |
| New / next / prev / goto tab | `prefix` then `c`, `n`, `p`, `1`–`9` |
| New window / switch session / close | `prefix` then `w`, `s`, `x` |
| Split right / down | `prefix` then `\`, `-` |
| Zoom / balance splits | `prefix` then `z`, `b` |
| Focus / move split | `prefix` then `h` `j` `k` `l` / `Shift+h` `j` `k` `l` |
| Copy mode / paste / page scroll | `prefix` then `[`, `]`, `Ctrl+u`, `Ctrl+d` |
| Resize mode | `prefix` then `r`, then `hjkl` (`Shift` for larger step), `b` balance, `Enter`/`Esc` leave |

Reload keybinds with `rex config reload` (or `prefix` then `Shift+r`).

### Karabiner

| Action | Keys |
|--------|------|
| Escape / Hyper (`Cmd+Ctrl+Opt+Shift`) | Tap `Caps Lock` / Hold `Caps Lock` |
| Vim arrows / line end | `Hyper+h` `j` `k` `l` / `Hyper+;` |

### Neovim and Zed

Both start in normal mode. In Neovim, `Space s k` searches every keymap, `KEYMAP.md` lists the full mapping, and `nvim/.config/nvim/USAGE.md` covers daily workflows. Both wait `400ms` after a prefix to show which-key hints.

| Action | Neovim | Zed |
|--------|--------|-----|
| Find file | `Space Space` or `Space f f` | same |
| Search text | `Space /` or `Space s g` | same |
| Recent files / projects | `Space f r` / `Space f p` | `Space f r` open tabs / `Space f p` |
| File tree | `Space e` | `Space e` toggles right dock |
| Hover | `K` | `K` |
| Signature help | `Ctrl+s` in insert | `Ctrl+s` or `Ctrl+h` in insert |
| Definition / references | `g d` / `g r r` | same |
| Rename / code action | `Space c r` / `Space c a` | same |
| Format | `Space c f` | `Space c f` |
| Diagnostics | `]d` `[d`, `]e` `[e`, `Space x x` / `x X` / `c d` | same |
| Fold toggle / close / open | `za` / `zc` / `zo` | `z a` / `z c` / `z o` |
| Fold all / open all | `zM` / `zR` | `z Shift+m` / `z Shift+r` |
| Half-page down/up | `Ctrl+d` / `Ctrl+u` | |
| Jump back / forward | `Ctrl+o` / `Ctrl+i` | same |
| Clear search highlight / cancel | `Esc` or `Ctrl+c` | `Ctrl+c` |
| Pane left/down/up/right | `Ctrl+h` `j` `k` `l` | same |
| Split right / below | `Space w \|` / `Space w -` | same |
| Close split / maximize | `Space w d` / `Space w m` | `Space w d` closes tab, `Space w m` maximizes |
| Terminal | `Space f t` | `Space f t` |
| Move lines | `Alt+j` / `Alt+k` | same |
| Tabs 1–9 | | `Space 1`–`9` |
| Jump | `s` (2 chars), `S` (syntax node) | |
| Lazygit | `Space g g` | Right Git panel |

In the Zed project panel: `a` new file, `A` new directory, `r` rename, `d` delete, `x`/`c`/`p` cut/copy/paste, `q` close. Neovim renders images inline in Markdown and opens image files directly via `snacks.image` (powered by Rex's Kitty graphics protocol, `magick`, `gs`, `tectonic`, and `mmdc`).

### Shell

| Action | Command or keys |
|--------|-----------------|
| History | `Ctrl+R` (Atuin) |
| Pick a file, branch, or commit in a repo | `Ctrl+G` (`fzf-git`) |
| Change directory / previous | `z name` (or `cd name`), `cdd` |
| List / hidden / tree | `ls`, `la`, `tree` |
| View a file | `cat`, `catt` to page |
| Git status / stage / commit / push / pull | `gs`, `ga`, `gc "msg"`, `gp`, `gl` |
| Diff / staged diff / graph | `gd`, `gds`, `glog` |
| Lazygit / clear | `lg`, `c` |

## Tools

- **fastfetch**: Run `fastfetch` on demand for system info.
- **cliamp**: Installed via `Brewfile` (`bjarneo/cliamp/cliamp`). Play a folder with `cliamp ~/Music`; `q` quits, `?` shows keys. Keep any API tokens in `~/.zshrc.local` as `${VAR}`.
- **Yazi**: Terminal file manager (`yazi`). Dotfiles are shown by default (`.` toggles).
- **mactop**: Apple Silicon monitor (`mactop`). Dark/light palette is managed via `~/.mactop/theme-{dark,light}.json` → `~/.mactop/theme.json`.
- **SketchyBar**: Run as a background LaunchAgent instead of keeping a terminal attached:

```bash
ln -sf /opt/homebrew/opt/sketchybar/homebrew.mxcl.sketchybar.plist ~/Library/LaunchAgents/
launchctl bootout gui/$(id -u)/homebrew.mxcl.sketchybar 2>/dev/null || true
killall sketchybar 2>/dev/null || true
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/homebrew.mxcl.sketchybar.plist
```

## Local overrides

- `~/.zshrc.local` for machine PATH and shell overrides
- `~/.gitconfig.local` for Git identity and secrets

## Dependencies

Managed via Homebrew in [Brewfile](Brewfile):

| Category | Tools |
|----------|-------|
| Core | git, lazygit, stow, fzf, fd, ripgrep, git-delta |
| Shell | starship, sheldon, eza, bat, zoxide, atuin, direnv, fastfetch, mactop |
| Editor | neovim, zed, tree-sitter-cli, imagemagick, ghostscript, tectonic, mermaid-cli |
| Agents & CLI | opencode, cliamp, yazi, tldr, jq, just, dust, switchaudio-osx, cargo-binstall |
| Desktop | aerospace, karabiner-elements, sketchybar, borders, alt-tab, localsend, squirrel-app |

Rex is not on Homebrew — download it from <https://superlogical.com/rex/download>.

## Uninstall

```bash
cd ~/dotfile
stow -D -t ~ zsh git sheldon nvim starship opencode agy lazygit \
  rex aerospace karabiner sketchybar borders zed \
  fastfetch bat cliamp yazi mactop rime
```

## License

MIT
