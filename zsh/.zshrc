# ============================================
# Zsh Configuration — powered by Sheldon
# ============================================

export ZSH_COMPDUMP="$HOME/.cache/zsh/zcompdump-$ZSH_VERSION"
export EDITOR=nvim
export VISUAL=nvim
# .zprofile, .zshrc.local and tool installers all prepend to PATH; keep it free of duplicates.
typeset -U path PATH

# Dynamic dark/light theme env (JQ_COLORS, FZF_DEFAULT_OPTS, STARSHIP_CONFIG, LG_CONFIG_FILE).
_load_theme_env() {
  if [[ -f "$HOME/.local/state/theme/theme.zsh" ]]; then
    source "$HOME/.local/state/theme/theme.zsh"
  elif [[ -f "$HOME/.config/zsh/theme-dark.zsh" ]]; then
    source "$HOME/.config/zsh/theme-dark.zsh"
  fi
}
_load_theme_env

# Zero-polling live theme reload via SIGUSR1 from theme-switch (interactive shells only).
if [[ -o interactive ]]; then
  _theme_pid_dir="$HOME/.local/state/theme/zsh-pids"
  mkdir -p "$_theme_pid_dir"
  ps -p $$ -o lstart= > "$_theme_pid_dir/$$" 2>/dev/null || : > "$_theme_pid_dir/$$"
  zshexit_functions+=(_theme_unregister_pid)
  _theme_unregister_pid() { rm -f "$HOME/.local/state/theme/zsh-pids/$$" 2>/dev/null; }
  TRAPUSR1() {
    _load_theme_env
    zle && zle reset-prompt 2>/dev/null || true
  }
fi

# Ctrl+G opens the git picker. zsh-vi-mode resets keys, so this runs from zvm_after_init.
fzf-git-menu-widget() {
  if ! git rev-parse --is-inside-work-tree &>/dev/null; then
    zle -M 'fzf-git: not a git repository'
    return
  fi
  local action
  action=$(printf '%s\n' files branches hashes tags remotes stashes worktrees \
    | fzf --prompt='git> ' --height=40% --reverse --bind='ctrl-j:down,ctrl-k:up') || true
  zle reset-prompt
  [[ -n $action ]] && zle "fzf-git-${action}-widget"
}

fzf_git_setup() {
  [[ -f "$HOME/.config/zsh/fzf-git.sh" ]] || return
  source "$HOME/.config/zsh/fzf-git.sh"
  zle -N fzf-git-menu-widget
  local mode object letter
  for object in files branches tags remotes hashes stashes lreflogs each_ref worktrees; do
    letter=${object[1]}
    for mode in emacs vicmd viins; do
      bindkey -M "$mode" -r "^G^${(U)letter}"
      bindkey -M "$mode" -r "^G${letter}"
    done
  done
  for mode in emacs vicmd viins; do
    bindkey -M "$mode" '^G' fzf-git-menu-widget
  done
}

function zvm_after_init() {
  # zsh-vi-mode resets keymaps on init, so fzf / atuin / history-search bindings belong here.
  if command -v fzf &>/dev/null; then
    source <(fzf --zsh)
  fi
  fzf_git_setup
  if command -v atuin &>/dev/null; then
    eval "$(atuin init zsh --disable-up-arrow)"
  fi
  bindkey '^[[A' history-beginning-search-backward-end
  bindkey '^[[B' history-beginning-search-forward-end
}

# --- Sheldon (plugin manager) ---
eval "$(sheldon source)"

# --- Completion ---
# Every completion directory joins fpath before the first compinit, so the cache
# below is the only dump in use. A bare `compinit` would read ~/.zcompdump instead.
# Regenerate _rex with `rex completion zsh`.
fpath=(~/.config/zsh/completions $fpath)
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
alias theme='theme-switch'
alias rsynct='rsync -avh --progress --partial'

# Git. gs/ga/gc/glog stay short; the rest follow the common git-plugin set.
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
  alias fh="history 1 | sed -E 's/^[[:space:]]*[0-9]+[[:space:]]+//' | fzf"
  fcd() { local dir; dir=$(fd --type d --hidden --exclude .git | fzf) && cd "$dir" }
  fgb() { local branch; branch=$(git branch --format='%(refname:short)' | fzf) && git checkout "$branch" }
  fgl() { git log --oneline | fzf --preview 'git show {1}' | awk '{print $1}' }
  fkill() { local pid; pid=$(ps aux | fzf --header-lines=1 | awk '{print $2}') && [[ "$pid" =~ ^[0-9]+$ ]] && kill -9 "$pid" }
  fman() { local cmd; cmd=$(print -l ${(k)commands} | fzf) && man "$cmd" }
fi

if command -v yazi &>/dev/null; then
  # Official Yazi shell wrapper: `q` exits and cd's into the last directory; `Q` keeps cwd.
  y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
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
