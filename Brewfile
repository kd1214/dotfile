# dotfiles dependency bundle.
# Run: just brew

# Taps for formulae/casks not in homebrew-core
tap "FelixKratz/formulae"
tap "nikitabobko/tap"

# Core: required for stow and shell
brew "git"
brew "lazygit"
brew "stow"
brew "fzf"
brew "fd"
brew "ripgrep"

# Shell / prompt
brew "starship"
brew "sheldon"
brew "eza"
brew "bat"
brew "zoxide"
brew "atuin"
brew "direnv"

# Editor / agents
brew "neovim"
brew "tree-sitter-cli" # nvim-treesitter (main) builds every parser with `tree-sitter build`
brew "opencode"

# Helpers
brew "jq"
brew "switchaudio-osx" # SketchyBar audio device switchers
brew "just"
brew "git-delta"
brew "imagemagick" # Neovim snacks.image converts non-PNG pictures
brew "ghostscript" # snacks.image renders PDF files
brew "tectonic" # snacks.image renders LaTeX math
brew "mermaid-cli" # snacks.image renders Mermaid diagrams

# Desktop (macOS)
brew "sketchybar"
cask "nikitabobko/tap/aerospace"

# GUI apps
# Rex has no cask: download it from https://superlogical.com/rex/download
cask "squirrel-app"
cask "font-symbols-only-nerd-font" # icon glyphs for eza, starship
# zed and karabiner-elements are installed outside Homebrew on this machine; kept for fresh installs
cask "karabiner-elements" unless File.exist?("/Applications/Karabiner-Elements.app")
cask "zed" unless File.exist?("/Applications/Zed.app")
