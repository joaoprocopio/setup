#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

if is_admin; then
  # Desktop app for coding agents, https://github.com/pingdotgg/t3code#install, from a .deb with no apt repository, so rerun the step to update it.
  tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/pingdotgg/t3code/releases/latest)"
  base="https://github.com/pingdotgg/t3code/releases/download/${tag##*/}"
  deb="T3-Code-${tag##*/v}-amd64.deb"

  curl -#fSL "$base/$deb" -o "$WORK/$deb"
  # SHA256SUMS leaves out the .deb, so the hash comes from the base64 sha512 in the updater manifest.
  curl -fsSL "$base/latest-linux.yml" -o "$WORK/latest-linux.yml"
  sha512="$(awk -v url="$deb" '$NF == url { getline; print $2; exit }' "$WORK/latest-linux.yml")"
  if [ -z "$sha512" ]; then
    echo "$STEP: latest-linux.yml has no sha512 for $deb" >&2
    exit 1
  fi
  echo "$(echo "$sha512" | base64 -d | od -An -tx1 | tr -d ' \n')  $WORK/$deb" | sha512sum --check --strict -

  apt_install "$WORK/$deb"
fi
