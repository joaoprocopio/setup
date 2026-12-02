#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# Rancher CLI, https://github.com/rancher/rancher-cli/blob/main/REFERENCE.md#manual-download--verification, from the release, because there is no apt package.
tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/rancher/rancher-cli/releases/latest)"
base="https://github.com/rancher/rancher-cli/releases/download/${tag##*/}"

curl -fsSL "$base/SHA256SUMS" -o "$WORK/SHA256SUMS"
# The CLI runs its credential helper as rancher-credential-<name> from the same PATH.
for name in rancher rancher-credential-vault; do
  binary="$name-linux-amd64"
  curl -#fSL "$base/$binary" -o "$WORK/$binary"
  (cd "$WORK" && awk -v name="$binary" '$2 == name' SHA256SUMS | sha256sum --check --strict -)
  install -m 0755 "$WORK/$binary" "$HOME/.local/bin/$name"
done

rc_block ~/.zshrc <<'EOF'
source <("$HOME/.local/bin/rancher" completion zsh)
EOF

"$HOME/.local/bin/rancher" --version

note "run \`rancher auth login <name> --url <rancher-url> --default --token-stdin\` with a read-only API key, then \`rancher auth status\`"
