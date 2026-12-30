# AGENTS.md

macOS GNU Stow dotfiles repo. Every top-level directory not listed in `.stow-local-ignore` is a Stow package mirroring `$HOME`.

## Verified Commands

Safe sandbox checks (all verified `exit 0`):

```bash
just --list
python3 -m py_compile theme/gen.py sketchybar/.config/sketchybar/plugins/timer.py && python3 theme/gen.py --list
bash -n install.sh theme/install-watcher.sh zsh/.local/bin/theme-switch borders/.config/borders/*.sh borders/.config/borders/bordersrc sketchybar/.config/sketchybar/*.sh sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/items/*.sh sketchybar/.config/sketchybar/plugins/*.sh
zsh -n zsh/.zshrc zsh/.zprofile zsh/.zshenv zsh/.config/zsh/*.zsh zsh/.config/zsh/fzf-git.sh
jq empty agy/.local/share/agy-themes/*.json karabiner/.config/karabiner/karabiner.json mactop/.mactop/*.json nvim/.config/nvim/lazy-lock.json opencode/.config/opencode/cli.json opencode/.config/opencode/themes/*.json zed/.config/zed/themes/eldritch.json
```

Host-only maintenance (mutate `$HOME`, macOS services, or require unsandboxed network/Xcode CLT):
- `just stow` — pre-creates runtime dirs and runs `stow --no-folding -R -t "$HOME"` across all packages in `justfile`.
- `just theme` — runs `python3 theme/gen.py`, `bat cache --build`, and `theme-switch sync`.
- `just theme-watch` / `just theme-mode [auto|dark|light|status]` / `just theme-toggle` — install or control zero-polling appearance switching.
- `just brew` / `just brew-drift` — apply or audit `Brewfile`.
- `just doctor` — check broken `~/.config` symlinks, Zsh startup time, and running desktop daemons (`AeroSpace`, `sketchybar`, `borders`, `appearance-watch`).
- `./install.sh` — one-time macOS bootstrap (Xcode CLT, Homebrew, `brew bundle`, `--no-folding` stow, Sheldon lock, SketchyBar helper build, `appearance-watch` LaunchAgent, lazygit Application Support symlink, `bat cache --build`, macOS defaults).

## Real-Surface Smoke Recipe

Exercise real Stow linking and `theme-switch` without mutating `$HOME`:

```bash
tmp=$(mktemp -d) && mkdir -p "$tmp/.config/cliamp" "$tmp/.mactop" "$tmp/.config/rex" \
  && stow --no-folding -n -R -t "$tmp" $(just --evaluate packages) && rm -rf "$tmp"
tmp=$(mktemp -d) && HOME="$tmp" zsh/.local/bin/theme-switch status && rm -rf "$tmp"
```

After palette edits, run `python3 theme/gen.py` and verify `GIT_CONFIG_GLOBAL=/dev/null git diff` matches expectations. On the host, finish with `just doctor` (and `rex config reload` or `prefix Shift+r` for Rex keybind edits).

## Architecture Boundaries

- **Package membership**: Adding a package requires creating `<name>/.config/<name>/...` (or `<name>/.file`), adding `<name>` to `justfile` (`packages`) and `install.sh`, and adding the formula/cask to `Brewfile` (skip `Brewfile` for non-Homebrew tools like Rex). Non-package roots (`theme/`, `install.sh`, `justfile`, docs, etc.) must stay in `.stow-local-ignore`.
- **Single theme source of truth**: Edit `theme/palettes/eldritch-{dark,light}.toml`, then run `just theme` (`python3 theme/gen.py`). Runtime switching via `theme-switch` (`Alt+Shift+t`) or `appearance-watch` (`com.dotfile.appearance-watch`) writes only to `~/.local/state/theme/` (zero repo diff) and hot-reloads borders, SketchyBar, Neovim (`SIGUSR1`), interactive Zsh shells (`SIGUSR1`), delta, mactop, and agy (`~/.gemini/antigravity-cli/themes/eldritch.json`).
- **Shell layering**: `.zprofile` initializes Homebrew; `.zshrc` loads Sheldon, history (`~/.local/state/zsh/history`), completions (`~/.cache/zsh/`), aliases, and tools. Machine-specific overrides live strictly outside git in `~/.zshrc.local` and `~/.gitconfig.local`.
- **Rex multiplexer**: Not on Homebrew; Ghostty and herdr are retired (do not reinstall them). Keybinds live in `rex/.config/rex/init.lua` using a `cmd+a` prefix (so readline keeps `ctrl+a`; Select All moved to `cmd+shift+a`) with AeroSpace-style navigation (`hjkl` focus, `shift+hjkl` move, numbers for tabs, `prefix r` exclusive resize mode). Theme/font/appearance live in Rex Settings (import palettes from `rex/.config/rex/themes/`). CLI is symlinked at `~/.local/bin/rex`; regenerate completions via `rex completion zsh > zsh/.config/zsh/completions/_rex`.

## Repo Landmines

- **Generated files without a `GENERATED` header**: `theme/gen.py` overwrites `mactop/.mactop/theme-{dark,light}.json`, `agy/.local/share/agy-themes/eldritch-{dark,light}.json`, `rex/.config/rex/themes/eldritch-{dark,light}`, and rewrites the `  theme:` block inside `lazygit/.config/lazygit/config.yml` in-place. Never hand-edit them; edit `theme/palettes/*.toml` instead.
- **Hand-maintained themes (not touched by `theme/gen.py`)**: `bat/.config/bat/themes/eldritch-dark.tmTheme` (requires `bat cache --build`; light mode uses built-in `GitHub`), `opencode/.config/opencode/themes/eldritch-dark.json`, `cliamp/.config/cliamp/themes/eldritch-dark.toml`, and `rime/Library/Rime/squirrel.custom.yaml`.
- **Stow directory folding**: Never run bare `stow` without pre-creating `~/.config/cliamp`, `~/.mactop`, and `~/.config/rex` and passing `--no-folding` (or use `just stow`), or runtime logs/state fold into the repo.
- **macOS host-only paths & builds**: `lazygit` reads `~/Library/Application Support/lazygit/config.yml` (symlinked by `install.sh`; runtime dark/light switching overrides via `LG_CONFIG_FILE`). `sketchybarrc` skips CPU/GPU/RAM items unless `make -C sketchybar/.config/sketchybar/helper` is built. Compiling `theme/appearance-watch.c` (`clang`/`xcode-select`) fails inside the sandbox.
- **Sandbox & search quirks**: `rg` skips `.config/` unless `--hidden` is passed. Inside a sandbox without `$HOME` read access, `git` fails loading `~/.local/state/theme/delta.gitconfig` unless `GIT_CONFIG_GLOBAL=/dev/null` is set. `jq empty` excludes JSONC files (`opencode.jsonc`, `zed/settings.json`, `zed/keymap.json`).
