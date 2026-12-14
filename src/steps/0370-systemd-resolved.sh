#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

if is_admin; then
  # The package links /etc/resolv.conf to the stub resolver, keeps the old file as /etc/.resolv.conf.systemd-resolved.bak, and starts the service.
  apt_install systemd-resolved

  # NetworkManager picks its DNS backend at startup, and a restart keeps the active connections.
  sudo systemctl try-restart NetworkManager.service
  resolvectl status >/dev/null
fi
