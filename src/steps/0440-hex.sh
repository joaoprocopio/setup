#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

if is_admin; then
  # Local voice dictation, https://github.com/anomalyco/hex#downloads, from a .deb with no apt repository, so rerun the step to update it.
  curl -fsSL https://api.github.com/repos/anomalyco/hex/releases/latest -o "$WORK/release.json"
  # The release ships no SHA256SUMS, so the hash comes from the digest GitHub records for the asset.
  read -r url digest < <(jq -er '.assets[] | select(.name | test("^hex-[0-9.]+-linux-x64\\.deb$")) | "\(.browser_download_url) \(.digest)"' "$WORK/release.json")
  deb="${url##*/}"

  curl -#fSL "$url" -o "$WORK/$deb"
  echo "${digest#sha256:}  $WORK/$deb" | sha256sum --check --strict -

  apt_install "$WORK/$deb"
fi
