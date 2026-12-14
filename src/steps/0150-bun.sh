#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

needs base unzip

# bun completions skips its own ~/.zshrc edit when it finds the lines it would write.
rc_block ~/.zshrc <<'RC'
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
# bun completions
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"
RC

# With bun on PATH, the installer finds it and leaves ~/.zshrc alone.
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# https://bun.com/docs/installation
curl -fsSL https://bun.com/install | bash
