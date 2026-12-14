#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

needs claude-code claude

# https://github.com/cursor/plugins/blob/main/pstack/README.md
claude plugin marketplace add cursor/plugins
claude plugin install pstack@cursor-plugins
