#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

if is_admin; then
  apt_install zsh git curl
fi

if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$(command -v zsh)" ]; then
  if is_admin; then
    sudo chsh -s "$(command -v zsh)" "$USER"
    note "log out and back in to make zsh your shell"
  else
    note "ask the admin account to run \`sudo chsh -s $(command -v zsh) $USER\`, then log out and back in"
  fi
fi

# This step used to install Oh My Zsh, whose template sits in ~/.zshrc above the first block.
if [ -d "$HOME/.oh-my-zsh" ]; then
  if [ -n "$(find "$HOME/.oh-my-zsh/custom" -type f ! -name 'example.*' 2>/dev/null)" ]; then
    echo "$STEP: move your files out of ~/.oh-my-zsh/custom, then run this step again" >&2
    exit 1
  fi
  awk '/^# >>> tools: /{ found = 1 } found' ~/.zshrc >"$WORK/zshrc"
  cat "$WORK/zshrc" >~/.zshrc
  rm -rf "$HOME/.oh-my-zsh"
fi

# Every startup loads the compiled completion dump, and rebuilds it only when a directory in fpath changed after it.
rc_block ~/.zshrc <<'EOF'
alias docker-compose="docker compose"
alias k="kubectl"
alias dk="docker"
alias dkc="docker compose"
alias ls="ls --color=auto"
alias ll="ls -lhaF --group-directories-first"

export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH"

HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=10000
setopt extended_history hist_expire_dups_first hist_ignore_dups hist_ignore_space hist_verify share_history
setopt auto_cd auto_pushd pushd_ignore_dups interactive_comments complete_in_word always_to_end

bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line '^[OH' beginning-of-line '^[[F' end-of-line '^[OF' end-of-line
bindkey '^[[3~' delete-char '^[[1;5C' forward-word '^[[1;5D' backward-word '^[[Z' reverse-menu-complete

fpath=(~/.local/share/zsh/site-functions $fpath)
autoload -Uz compinit
() {
  local dump=~/.zcompdump dir
  for dir in $fpath; do
    if [[ ! -e $dump.zwc || $dir -nt $dump.zwc ]]; then
      compinit -d $dump
      zcompile $dump
      return
    fi
  done
  compinit -C -d $dump
}
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ''

# The prompt reads the git branch from .git/HEAD, so it starts no process.
_prompt() {
  local dir=$PWD git head branch
  while :; do
    if [[ -d $dir/.git ]]; then
      git=$dir/.git
      break
    elif [[ -f $dir/.git ]]; then
      read -r git <$dir/.git
      git=${git#gitdir: }
      [[ $git = /* ]] || git=$dir/$git
      break
    fi
    [[ -z $dir ]] && break
    dir=${dir%/*}
  done
  if [[ -n $git ]] && read -r head <$git/HEAD 2>/dev/null; then
    if [[ $head = 'ref: refs/heads/'* ]]; then branch=${head#ref: refs/heads/}; else branch=${head[1,7]}; fi
  fi
  PROMPT=$'\n%B%F{cyan}%~%f%b'
  [[ -n $branch ]] && PROMPT+=" on %B%F{magenta}${branch//\%/%%}%f%b"
  PROMPT+=$'\n%(?.%F{green}.%F{red})%B>%b%f '
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _prompt
EOF

# Every zsh reads ~/.zshenv, so an unmatched glob in `zsh -c` passes through instead of aborting.
rc_block ~/.zshenv <<'EOF'
setopt NO_NOMATCH
EOF

rc_block ~/.bashrc <<'EOF'
export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH"
EOF
