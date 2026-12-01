#!/usr/bin/env bash
set -euo pipefail

# Repository file locations vary between Fedora releases.
if ! rpm -q rpmfusion-free-release rpmfusion-nonfree-release >/dev/null 2>&1; then
  printf '→ Installing RPM Fusion repositories...\n'

  sudo dnf install -y \
    "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
    "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"
fi

printf '→ Configuring RPM Fusion...\n'

sudo dnf config-manager setopt fedora-cisco-openh264.enabled=1

sudo dnf install -y \
  rpmfusion-free-appstream-data \
  rpmfusion-nonfree-appstream-data

if ! rpm -q rpmfusion-free-release-tainted rpmfusion-nonfree-release-tainted >/dev/null 2>&1; then
  printf '→ Installing RPM Fusion tainted repositories...\n'

  sudo dnf install -y \
    rpmfusion-free-release-tainted \
    rpmfusion-nonfree-release-tainted
fi

printf '\n✔ RPM Fusion setup complete.\n'
