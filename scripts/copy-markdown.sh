#!/usr/bin/env bash
set -euo pipefail

# Copy only the Markdown files from one directory to another, keeping the
# folder structure and skipping whatever the source's .gitignore files ignore.
#
# Usage: copy-markdown.sh <source> <destination>
#
# rsync does not read .git/info/exclude or the global gitignore, and it
# treats a "!" line differently from git, so a negated pattern is not
# re-included.

if [[ $# -ne 2 ]]; then
  echo "Usage: $(basename "$0") <source> <destination>" >&2
  exit 1
fi

readonly source_dir="${1%/}"
readonly destination_dir="$2"

# rsync applies the first rule that matches, so the order matters:
#   1. ':- .gitignore' reads the .gitignore in each source folder and
#      excludes what it lists, before any include can let a file through.
#   2. '*/' lets rsync walk into every folder that is not ignored.
#   3. '*.md' keeps Markdown files, and '*' drops everything else.
# --prune-empty-dirs skips folders that end up with no Markdown in them.
rsync -a \
  --filter=':- .gitignore' \
  --include='*/' \
  --include='*.md' \
  --exclude='*' \
  --prune-empty-dirs \
  "$source_dir/" "$destination_dir/"
