#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

needs claude-code claude

# https://github.com/michael-denyer/pstack-claude
claude plugin marketplace add michael-denyer/pstack-claude
claude plugin install pstack@pstack-claude
