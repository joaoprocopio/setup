#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

needs fnm

# fnm puts node on PATH only in ~/.zshrc, which bash does not read.
eval "$(fnm env --shell bash)"
needs fnm npm

# agent-browser uses the Chrome from the chrome step.
npm install --global agent-browser
