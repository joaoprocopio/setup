#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

needs fnm

# fnm puts node on PATH only in ~/.zshrc, which bash does not read.
eval "$(fnm env --shell bash)"
needs fnm npm

# npm 12 blocks install scripts, and without this one every call starts through Node.
npm install --global --allow-scripts=agent-desktop agent-desktop
