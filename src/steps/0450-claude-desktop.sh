#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

if is_admin; then
  # https://code.claude.com/docs/en/desktop-linux, and the package's postinst adds no second entry while this one exists.
  apt_source claude-desktop https://downloads.claude.ai/claude-desktop/key.asc https://downloads.claude.ai/claude-desktop/apt/stable stable main

  # The docs pin this fingerprint, so a swapped key leaves the machine before apt installs anything it signed.
  keyring=/etc/apt/keyrings/claude-desktop.asc
  mkdir -m 700 "$WORK/gnupg"
  fingerprints="$(GNUPGHOME="$WORK/gnupg" gpg --show-keys --with-colons "$keyring" | awk -F: '$1 == "fpr" { print $10 }')"
  if [ "$fingerprints" != 31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE ]; then
    sudo rm -f "$keyring" /etc/apt/sources.list.d/claude-desktop.sources
    echo "$STEP: $keyring has fingerprints [$fingerprints], want 31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE; removed it and its apt source" >&2
    exit 1
  fi

  # Recommends bring QEMU, OVMF and virtiofsd for Cowork's VM.
  apt_install claude-desktop

  # Cowork opens /dev/vhost-vsock, which needs this module and the kvm group.
  echo vhost_vsock | sudo tee /etc/modules-load.d/vhost_vsock.conf >/dev/null
  sudo modprobe vhost_vsock
  sudo usermod -aG kvm "$USER"
fi

if ! id -nG | grep -qw kvm; then
  if is_admin; then
    note "log out and back in so Cowork can use the kvm group"
  else
    note "for Cowork, run \`sudo usermod -aG kvm $USER\` from the admin account, then log out and back in"
  fi
fi
