#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# https://code.claude.com/docs/en/setup
if ! command -v claude >/dev/null; then
  curl -fsSL https://claude.ai/install.sh | bash
fi

# $ASSETS mirrors ~/.claude, except claude.json, which installs to ~/.claude.json.
mkdir -p ~/.claude
rsync -a --omit-dir-times --exclude=/settings.json --exclude=/claude.json \
  --itemize-changes "$ASSETS/" ~/.claude/

# Deep-merges instead of copying, because Claude Code keeps its login and project state in these files.
json_merge() {
  local asset=$1 target=$2 live=()
  if [ -f "$target" ]; then live=("$target"); fi
  jq -s 'reduce .[] as $s ({}; . * $s)' "${live[@]}" "$asset" >"$WORK/merged.json"
  rsync --checksum --itemize-changes "$WORK/merged.json" "$target"
}
json_merge "$ASSETS/settings.json" ~/.claude/settings.json
json_merge "$ASSETS/claude.json" ~/.claude.json

rc_block ~/.zshrc <<'EOF'
alias haiku='claude --model haiku'
alias sonnet='claude --model sonnet'
EOF
