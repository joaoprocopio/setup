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

# Ghostty sends arrows and Delete with Shift, Alt, or Ctrl as ESC[1;<mod>X and ESC[3;<mod>~, which zsh prints as text unless bound.
for mod in 2 3 4 5 6 7; do
  bindkey "^[[1;${mod}A" up-line-or-history "^[[1;${mod}B" down-line-or-history
  bindkey "^[[1;${mod}C" forward-char "^[[1;${mod}D" backward-char "^[[3;${mod}~" delete-char
done
bindkey '^[[1;3C' forward-word '^[[1;3D' backward-word '^[[1;5C' forward-word '^[[1;5D' backward-word
bindkey '^[[3;3~' kill-word '^[[3;5~' kill-word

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
