# Dotfiles maintenance tasks. Run `just` to list available recipes.

packages := "zsh git sheldon nvim starship opencode agy lazygit rex aerospace karabiner sketchybar zed bat rime"
stow_ignore := '(\.log|\.lock|(^|/)(ssh_config|automatic_backups))$'

default:
    @just --list

# Re-stow all packages into $HOME (without folding runtime-state directories)
stow:
    mkdir -p "$HOME/.config/rex"
    stow --no-folding -R --ignore='{{ stow_ignore }}' -t "$HOME" {{ packages }}

# Install / update Homebrew packages from Brewfile
brew:
    brew bundle --file=Brewfile

# Show Homebrew packages installed locally but not listed in Brewfile
brew-drift:
    brew bundle cleanup --file=Brewfile

# Health check: broken symlinks, zsh startup time, and desktop services
doctor:
    @echo "==> Broken symlinks under stowed targets"
    @for dir in "$HOME/.config" "$HOME/.local/share/agy-themes" "$HOME/Library/Rime"; do \
      [ -d "$dir" ] && find "$dir" -maxdepth 6 -type l ! -exec test -e {} \; -print || true; \
    done
    @echo "==> Zsh startup time (3 runs)"
    @for i in 1 2 3; do /usr/bin/time -p zsh -i -c exit 2>&1 | awk -v i="$i" '/^real/{print "  run " i ": " $2 "s"}'; done
    @echo "==> Desktop services"
    @for svc in AeroSpace sketchybar; do pgrep -x "$svc" >/dev/null && echo "  $svc: running" || echo "  $svc: stopped"; done
