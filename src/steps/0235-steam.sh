#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

if is_admin; then
  # https://wiki.debian.org/Steam: steam-installer is in contrib and needs the 32-bit libraries.
  sudo dpkg --add-architecture i386
  sudo apt-get update
  APT_UPDATED=1
  apt_install mesa-vulkan-drivers libglx-mesa0:i386 mesa-vulkan-drivers:i386 libgl1-mesa-dri:i386
  apt_install steam-installer
fi
