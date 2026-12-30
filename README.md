# dotfiles

Lean macOS dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/) — **AeroSpace**, **SketchyBar**, **Rex**, **Neovim**, **Zed**, and **Zsh**, unified under a static **Eldritch Dark** theme (zero background theme daemons).

## Packages

Each top-level directory is a Stow package mirroring `$HOME`:

- **Shell & Git**: `zsh`, `sheldon`, `starship`, `git`, `bat`, `lazygit`
- **Editors & AI**: `nvim`, `zed`, `rex`, `opencode`, `agy`
- **macOS Desktop & IME**: `aerospace`, `karabiner`, `sketchybar`, `rime`

## Install

```bash
git clone https://github.com/kd1214/dotfile.git ~/dotfiles
chmod +x ~/dotfiles/install.sh
/bin/bash ~/dotfiles/install.sh
exec zsh
```

Day-to-day maintenance:

```bash
just stow        # re-stow all packages with --no-folding
just brew        # sync Homebrew formulae & casks from Brewfile
just doctor      # check broken symlinks, Zsh startup time, AeroSpace & sketchybar
```

## Theme (Eldritch Dark)

Static Eldritch Dark configs live directly inside each tool package (`starship.toml`, `git/.config/delta/theme-dark.gitconfig`, `bat/.config/bat/themes/eldritch-dark.tmTheme`, `lazygit/config.yml`, `nvim/lua/sethy/palette.lua`, `zed/themes/eldritch.json`, `sketchybar/colors.sh`, `rex/themes/eldritch-dark`, `agy/.local/share/agy-themes/eldritch-dark.json`, `opencode/themes/eldritch-dark.json`, `rime/Library/Rime/squirrel.custom.yaml`).

## Keybinds

- **AeroSpace**: `Alt+hjkl` focus, `Alt+Shift+hjkl` move, `Alt+0..9` workspaces, `Alt+Shift+r` resize, `Alt+Shift+;` service, `Alt+t` SketchyBar timer.
- **Karabiner**: `CapsLock` → `Esc` (tap) / `Hyper` (hold), `Hyper+hjkl` arrows.
- **Rex**: prefix `Cmd+a` (keeps `Ctrl+a` for readline; Select All on `Cmd+Shift+a`), `prefix r` resize mode, `prefix ?` key hints, `prefix Shift+r` reload.
- **Neovim & Zed**: shared `Space` leader (`Space Space` files, `Space /` grep, `Space e` explorer, `Space g g` Lazygit, `Space x x` diagnostics).
