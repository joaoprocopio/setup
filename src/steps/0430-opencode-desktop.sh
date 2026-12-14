#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

if is_admin; then
  # Desktop app for opencode, https://opencode.ai/download, from a .deb with no apt repository, so rerun the step to update it.
  tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/anomalyco/opencode/releases/latest)"
  base="https://github.com/anomalyco/opencode/releases/download/${tag##*/}"
  deb="opencode-desktop-linux-amd64.deb"

  curl -#fSL "$base/$deb" -o "$WORK/$deb"
  curl -fsSL "$base/SHA256SUMS" -o "$WORK/SHA256SUMS"
  (cd "$WORK" && grep -F "  $deb" SHA256SUMS | sha256sum --check --strict -)

  apt_install "$WORK/$deb"
fi
