#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

if is_admin; then
  apt_install zsh git curl starship
fi

if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$(command -v zsh)" ]; then
  if is_admin; then
    sudo chsh -s "$(command -v zsh)" "$USER"
    note "log out and back in to make zsh your shell"
  else
    note "ask the admin account to run \`sudo chsh -s $(command -v zsh) $USER\`, then log out and back in"
  fi
fi

# Each run overwrites starship.toml.
mkdir -p ~/.config
starship preset plain-text-symbols -o ~/.config/starship.toml

rc_block ~/.zshrc <<'EOF'
alias docker-compose="docker compose"
alias k="kubectl"
alias dk="docker"
alias dkc="docker compose"
alias ls="ls --color=auto"
alias ll="ls -lhaF --group-directories-first"
alias grep="grep --color=auto"
alias diff="diff --color=auto"

# Debian's /etc/zsh/zshrc sets no HISTFILE, so without this zsh keeps no history on disk.
HISTFILE=~/.zsh_history
HISTSIZE=20000
SAVEHIST=20000
setopt share_history extended_history hist_ignore_all_dups hist_ignore_space hist_verify

# A leading # comments out the line, and Ctrl+S no longer freezes the terminal.
setopt interactive_comments
unsetopt flow_control

# Pasted or typed URLs get ? and & quoted.
autoload -Uz bracketed-paste-magic url-quote-magic
zle -N bracketed-paste bracketed-paste-magic
zle -N self-insert url-quote-magic

# Ghostty sends arrows and Delete with Shift, Alt, or Ctrl as ESC[1;<mod>X and ESC[3;<mod>~, which zsh prints as text unless bound.
for mod in 2 3 4 5 6 7; do
  bindkey "^[[1;${mod}A" up-line-or-history "^[[1;${mod}B" down-line-or-history
  bindkey "^[[1;${mod}C" forward-char "^[[1;${mod}D" backward-char "^[[3;${mod}~" delete-char
done
bindkey '^[[1;3C' forward-word '^[[1;3D' backward-word '^[[1;5C' forward-word '^[[1;5D' backward-word
bindkey '^[[3;3~' kill-word '^[[3;5~' kill-word

# Oh My Zsh's lib/key-bindings.zsh bound these, and neither zsh nor Debian's /etc/zsh/zshrc does.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search "${terminfo[kcuu1]:-^[OA}" up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search "${terminfo[kcud1]:-^[OB}" down-line-or-beginning-search
bindkey "${terminfo[kpp]:-^[[5~}" up-line-or-history "${terminfo[knp]:-^[[6~}" down-line-or-history
bindkey "${terminfo[kcbt]:-^[[Z}" reverse-menu-complete
bindkey '^X^E' edit-command-line '^[w' kill-region '^[m' copy-prev-shell-word ' ' magic-space
bindkey -s '^[l' '^q ls\n'

# Word motions stop at every symbol, so Alt+Left walks a path one directory at a time, as Oh My Zsh's lib/completion.zsh set it.
WORDCHARS=''

# LS_COLORS colors ls, the Tab menu, and other tools that read it.
eval "$(dircolors -b)"

# Tab opens a menu grouped by kind that ignores case, matches mid-word, completes the word around the cursor, and moves the cursor past it. Bun's block may have run compinit already.
(( $+functions[compdef] )) || { autoload -Uz compinit && compinit }
setopt complete_in_word always_to_end
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' group-name ''
zstyle ':completion:*' format 'Completing %d'

export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH"

eval "$(starship init zsh)"
EOF

# Every zsh reads ~/.zshenv, so an unmatched glob in `zsh -c` passes through instead of aborting.
rc_block ~/.zshenv <<'EOF'
setopt NO_NOMATCH
EOF

rc_block ~/.bashrc <<'EOF'
export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH"
EOF
