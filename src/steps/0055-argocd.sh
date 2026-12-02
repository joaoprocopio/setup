#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# Argo CD CLI, https://argo-cd.readthedocs.io/en/stable/cli_installation/#download-with-curl, from the release, because there is no apt package.
tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/argoproj/argo-cd/releases/latest)"
base="https://github.com/argoproj/argo-cd/releases/download/${tag##*/}"
binary=argocd-linux-amd64

curl -#fSL "$base/$binary" -o "$WORK/$binary"
curl -fsSL "$base/cli_checksums.txt" -o "$WORK/checksums.txt"
(cd "$WORK" && awk -v name="$binary" '$2 == name' checksums.txt | sha256sum --check --strict -)

install -m 0755 "$WORK/$binary" "$HOME/.local/bin/argocd"

rc_block ~/.zshrc <<'EOF'
source <("$HOME/.local/bin/argocd" completion zsh)
EOF

"$HOME/.local/bin/argocd" version --client --short
