#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# Secret scanner, https://github.com/betterleaks/betterleaks#installation, from the release, because Debian has no package and upstream has no install script.
tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/betterleaks/betterleaks/releases/latest)"
version="${tag##*/v}"
tarball="betterleaks_${version}_linux_x64.tar.gz"
base="https://github.com/betterleaks/betterleaks/releases/download/v$version"

curl -#fSL "$base/$tarball" -o "$WORK/$tarball"
curl -fsSL "$base/checksums.txt" -o "$WORK/checksums.txt"
(cd "$WORK" && grep -F "  $tarball" checksums.txt | sha256sum --check --strict -)

mkdir "$WORK/betterleaks"
tar -xzf "$WORK/$tarball" -C "$WORK/betterleaks" betterleaks
install -m 0755 "$WORK/betterleaks/betterleaks" "$HOME/.local/bin/betterleaks"

rc_block ~/.zshrc <<'EOF'
source <("$HOME/.local/bin/betterleaks" completion zsh)
EOF
