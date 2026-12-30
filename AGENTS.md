# AGENTS.md

macOS GNU Stow dotfiles repo. Every top-level directory not listed in `.stow-local-ignore` is a Stow package mirroring `$HOME`.

## Verified Commands

Safe sandbox checks (all verified `exit 0`):

```bash
just --list
python3 -m py_compile sketchybar/.config/sketchybar/plugins/timer.py
bash -n install.sh sketchybar/.config/sketchybar/*.sh sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/items/*.sh sketchybar/.config/sketchybar/plugins/*.sh
zsh -n zsh/.zshrc zsh/.zprofile zsh/.zshenv
jq empty agy/.local/share/agy-themes/eldritch-dark.json karabiner/.config/karabiner/karabiner.json nvim/.config/nvim/lazy-lock.json opencode/.config/opencode/cli.json opencode/.config/opencode/themes/eldritch-dark.json zed/.config/zed/themes/eldritch.json
```

Host-only maintenance (mutate `$HOME`, macOS services, or require unsandboxed network/Xcode CLT):
- `just stow` — pre-creates `~/.config/rex` and runs `stow --no-folding -R --ignore=... -t "$HOME"` across `packages` in `justfile`.
- `just brew` / `just brew-drift` — apply or audit `Brewfile`.
- `just doctor` — check broken symlinks (depth 6), Zsh startup time, and running desktop daemons (`AeroSpace`, `sketchybar`).
- `./install.sh` — one-time macOS bootstrap (Xcode CLT, Homebrew, `brew bundle`, `just stow`, Sheldon lock, lazygit Application Support & agy theme symlinks, `bat cache --build`, macOS defaults).

## Real-Surface Smoke Recipe

Exercise real Stow linking and headless Neovim Lua parsing without mutating `$HOME`:

```bash
tmp=$(mktemp -d) && mkdir -p "$tmp/.config/rex" \
  && stow --no-folding -n -R --ignore="$(just --evaluate stow_ignore)" -t "$tmp" $(just --evaluate packages) \
  && rm -rf "$tmp"
nvim --headless -u NONE -i NONE -c "lua for _, f in ipairs(vim.fn.glob('nvim/.config/nvim/**/*.lua', false, true)) do assert(loadfile(f)) end" -c "qa!"
```

On the host, finish with `just doctor` (and `rex config reload` or `prefix Shift+r` for Rex keybind edits).

## Architecture Boundaries

- **Package membership**: Adding a package requires creating `<name>/.config/<name>/...` (or `<name>/.file`), adding `<name>` to `justfile` (`packages`), and adding the formula/cask to `Brewfile` (skip `Brewfile` for non-Homebrew tools like Rex). Non-package roots must stay in `.stow-local-ignore`.
- **Static Eldritch Dark theme**: Single dark-only theme; no theme generator or appearance daemon. Each tool owns its own static Eldritch Dark config directly (no generated files).
- **Shell layering**: `.zprofile` initializes Homebrew; `.zshrc` loads Sheldon, history (`~/.local/state/zsh/history`), completions (`~/.cache/zsh/`, including on-demand `_rex`), aliases, static Eldritch Dark CLI env (`BAT_THEME`, `JQ_COLORS`, `FZF_DEFAULT_OPTS`), and tools. Machine-specific overrides live strictly outside git in `~/.zshrc.local` and `~/.gitconfig.local`.
- **Rex multiplexer**: Not on Homebrew; Ghostty and herdr are retired (do not reinstall them). Keybinds live in `rex/.config/rex/init.lua` using `cmd+a` prefix (Select All on `cmd+shift+a`) with AeroSpace-style navigation and `prefix r` exclusive resize mode. CLI is symlinked at `~/.local/bin/rex`; completions auto-generate into `~/.cache/zsh/completions/_rex`.

## Repo Landmines

- **Stow directory folding & runtime files**: Never run bare `stow` without pre-creating `~/.config/rex` and passing `--no-folding` + `--ignore` (or use `just stow`), or runtime files (`ssh_config`, `automatic_backups`) fold into the repo or collide.
- **macOS host-only paths & caches**: `lazygit` reads `~/Library/Application Support/lazygit/config.yml` and `agy` reads `~/.gemini/antigravity-cli/themes/eldritch.json` (both symlinked by `install.sh`). `bat/.config/bat/themes/eldritch-dark.tmTheme` requires `bat cache --build` after edits.
- **Sandbox & search quirks**: `rg` skips `.config/` unless `--hidden` is passed. `jq empty` excludes JSONC files (`opencode.jsonc`, `zed/settings.json`, `zed/keymap.json`). Inside a sandbox without `$HOME` read access, `git` needs `GIT_CONFIG_GLOBAL=/dev/null`.
