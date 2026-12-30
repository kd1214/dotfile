# ============================================
# Zsh Configuration — powered by Sheldon
# ============================================

export ZSH_COMPDUMP="$HOME/.cache/zsh/zcompdump-$ZSH_VERSION"
export EDITOR=nvim
export VISUAL=nvim
# .zprofile, .zshrc.local and tool installers all prepend to PATH; keep it free of duplicates.
typeset -U path PATH

# Static Eldritch Dark CLI/TUI colors (bat, jq, fzf).
export BAT_THEME="eldritch-dark"
export JQ_COLORS="38;2;183;191;206:38;2;241;108;117:38;2;55;244;153:38;2;241;108;117:38;2;241;252;121:38;2;4;209;249:38;2;255;255;255:38;2;152;122;251"
export FZF_DEFAULT_OPTS="--height=90% --reverse --border=rounded --padding=1 --bind=ctrl-j:down,ctrl-k:up \
--color=bg:#0a0a0a,bg+:#3d3d3d,fg:#ffffff,fg+:#ffffff,hl:#37f499,hl+:#04d1f9 \
--color=info:#b7bfce,prompt:#37f499,pointer:#f94dff,marker:#37f499,spinner:#f94dff \
--color=header:#987afb,border:#3d3d3d,gutter:#0a0a0a,query:#ffffff,separator:#525252"

function zvm_after_init() {
  # zsh-vi-mode resets keymaps on init, so fzf / atuin / history-search bindings belong here.
  if command -v fzf &>/dev/null; then
    source <(fzf --zsh)
  fi
  if command -v atuin &>/dev/null; then
    eval "$(atuin init zsh --disable-up-arrow)"
  fi
  bindkey '^[[A' history-beginning-search-backward-end
  bindkey '^[[B' history-beginning-search-forward-end
}

# --- Sheldon (plugin manager) ---
eval "$(sheldon source)"

# --- Completion ---
# Generate Rex completions into ~/.cache/zsh/completions on demand (keeps generated code out of git).
_zsh_comp_cache="$HOME/.cache/zsh/completions"
if command -v rex &>/dev/null && [[ ! -f "$_zsh_comp_cache/_rex" ]]; then
  mkdir -p "$_zsh_comp_cache"
  rex completion zsh > "$_zsh_comp_cache/_rex" 2>/dev/null || rm -f "$_zsh_comp_cache/_rex"
fi
fpath=("$_zsh_comp_cache" $fpath)
unset _zsh_comp_cache

# Use a daily compinit cache: rebuild only when missing or older than 24h.
mkdir -p "${ZSH_COMPDUMP%/*}"
autoload -Uz compinit
typeset -a _stale_compdump=($ZSH_COMPDUMP(N.mh+24))
if [[ ! -f "$ZSH_COMPDUMP" || ${#_stale_compdump} -gt 0 ]]; then
  compinit -d "$ZSH_COMPDUMP"
else
  compinit -C -d "$ZSH_COMPDUMP"
fi
unset _stale_compdump

# --- History ---
HISTFILE="$HOME/.local/state/zsh/history"
HISTSIZE=20000
SAVEHIST=20000

mkdir -p "${HISTFILE:h}"
if [[ ! -f $HISTFILE ]]; then
  touch $HISTFILE
  chmod 600 $HISTFILE
fi

setopt extendedhistory
setopt sharehistory
setopt histignoredups
setopt histignorespace
setopt autocd

autoload -Uz history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end

# --- Aliases ---
alias path='echo -e ${PATH//:/\\n}'
alias c='clear'
alias e='exit'
alias ..='cd ..'
alias ...='cd ../../'
alias vim='nvim'
alias rsynct='rsync -avh --progress --partial'

# Git shortcuts
alias gt='git'
alias gs='git status -sb'
alias gst='git status'
alias ga='git add .'
alias gaa='git add --all'
alias gc='git commit -m'
alias glog='git log --oneline --graph --all'
alias gd='git diff'
alias gds='git diff --staged'
alias gco='git checkout'
alias gb='git branch'
alias gp='git push'
alias gl='git pull'

# Rust: run cargo test without noisy dev-time warnings (matches Neovim/Zed check.ignore).
ct() {
  RUSTFLAGS="-A dead_code -A unused_imports -A unused_variables -A unused_must_use" cargo test "$@" -- --nocapture
}

# --- Tools ---
if command -v starship &>/dev/null; then
  eval "$(starship init zsh)" >/dev/null 2>&1
fi

if command -v fzf &>/dev/null; then
  export FZF_CTRL_T_OPTS="
    --preview 'bat -n --color=always {}'
    --bind 'ctrl-/:change-preview-window(down|hidden|)'"
  export FZF_COMPLETION_TRIGGER='::'
  export FZF_DEFAULT_COMMAND='fd --hidden --strip-cwd-prefix --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type=d --hidden --strip-cwd-prefix --exclude .git'

  alias f='fzf --preview "bat --style=numbers --color=always --line-range :500 {}"'
  fkill() { local pid; pid=$(ps aux | fzf --header-lines=1 | awk '{print $2}') && [[ "$pid" =~ ^[0-9]+$ ]] && kill -9 "$pid" }
  fman() { local cmd; cmd=$(print -l ${(k)commands} | fzf) && man "$cmd" }
fi

if command -v direnv &>/dev/null; then
  eval "$(direnv hook zsh)"
fi

if command -v eza &>/dev/null; then
  alias ls='eza --long --no-filesize --color=always --icons=always --no-user --group-directories-first'
  alias ll='ls'
  alias la='eza --long --all --no-filesize --color=always --icons=always --no-user --group-directories-first'
  alias tree='eza --tree --level=3 --all --icons=always --group-directories-first -I .git'
  alias dtree='eza --tree --level=3 --all --only-dirs --icons=always --group-directories-first -I .git'
fi

if command -v lazygit &>/dev/null; then
  alias lg='lazygit'
fi

if command -v bat &>/dev/null; then
  alias cat='bat --paging=never --style=plain'
  alias catt='bat'
  alias cata='bat --show-all --paging=never --style=plain'
fi

if command -v zoxide &>/dev/null; then
  eval "$(zoxide init zsh --no-cmd)"
  z() { __zoxide_z "$@" }
  zi() { __zoxide_zi "$@" }
  cd() {
    if [[ $# -eq 0 ]]; then
      builtin cd ~
    elif [[ "$1" == "--" || "$1" =~ ^-[PL]+$ || -d "$1" || "$1" == '-' || "$1" =~ ^[-+][0-9]+$ ]]; then
      builtin cd "$@"
    else
      __zoxide_z "$@"
    fi
  }
  alias cdd='cd -'
fi

# Node 22 (Homebrew keg-only) — required by Astro 7 / ESLint 10
[[ -d /opt/homebrew/opt/node@22/bin ]] && export PATH="/opt/homebrew/opt/node@22/bin:$PATH"

# --- Local overrides ---
# Machine-specific config (PATH additions, secrets, language SDKs,
# work-only aliases) belongs in ~/.zshrc.local so it always takes precedence.
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
