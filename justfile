# Dotfiles maintenance tasks. Run `just` to list available recipes.

packages := "zsh git sheldon nvim starship opencode agy lazygit rex aerospace karabiner sketchybar borders zed fastfetch bat cliamp yazi mactop rime"
stow_ignore := '(\.log|\.lock|_credentials\.json|(^|/)(history\.toml|favorites\.toml|radio_favorites\.toml|resume\.json|bookmarks_migrated|ssh_config|automatic_backups))$'

default:
    @just --list

# Re-stow all packages into $HOME (without folding runtime-state directories)
stow:
    mkdir -p "$HOME/.config/cliamp" "$HOME/.mactop" "$HOME/.config/rex"
    stow --no-folding -R --ignore='{{ stow_ignore }}' -t "$HOME" {{ packages }}

# Regenerate all dark + light palette targets and rebuild bat theme cache
theme:
    python3 theme/gen.py
    @if command -v bat >/dev/null 2>&1; then bat cache --build; fi
    @if command -v theme-switch >/dev/null 2>&1; then theme-switch sync --force; fi

# Build and install zero-polling macOS appearance watcher (Auto theme mode)
theme-watch:
    bash theme/install-watcher.sh

# Toggle dark/light theme (flips macOS appearance when in auto mode)
theme-toggle:
    theme-switch toggle

# Switch theme mode: auto | dark | light | status
theme-mode mode="status":
    theme-switch {{ mode }}

# Install / update Homebrew packages from Brewfile
brew:
    brew bundle --file=Brewfile

# Show Homebrew packages installed locally but not listed in Brewfile
brew-drift:
    brew bundle cleanup --file=Brewfile

# Health check: broken symlinks, zsh startup time, and desktop services
doctor:
    @echo "==> Broken symlinks under stowed targets"
    @for dir in "$HOME/.config" "$HOME/.mactop" "$HOME/.local/bin" "$HOME/.local/share/agy-themes" "$HOME/.local/state/theme" "$HOME/Library/Rime"; do \
      [ -d "$dir" ] && find "$dir" -maxdepth 6 -type l ! -exec test -e {} \; -print || true; \
    done
    @echo "==> Zsh startup time (3 runs)"
    @for i in 1 2 3; do /usr/bin/time -p zsh -i -c exit 2>&1 | awk -v i="$i" '/^real/{print "  run " i ": " $2 "s"}'; done
    @echo "==> Desktop services"
    @for svc in AeroSpace sketchybar borders appearance-watch; do pgrep -x "$svc" >/dev/null && echo "  $svc: running" || echo "  $svc: stopped"; done
