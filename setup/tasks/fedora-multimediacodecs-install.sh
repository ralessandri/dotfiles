#!/usr/bin/env bash
set -euo pipefail

if ! rpm -q rpmfusion-free-release rpmfusion-nonfree-release >/dev/null 2>&1; then
  printf '→ Error: RPM Fusion Free and Nonfree repositories are required.\n' >&2
  exit 1
fi

printf '→ Installing multimedia codecs...\n'

sudo dnf swap -y \
  ffmpeg-free \
  ffmpeg \
  --allowerasing

sudo dnf install -y \
  gstreamer1-plugins-base \
  gstreamer1-plugins-good \
  gstreamer1-plugins-bad-free \
  gstreamer1-plugins-bad-free-extras \
  gstreamer1-plugins-ugly \
  gstreamer1-plugin-openh264 \
  gstreamer1-libav \
  lame \
  x264 \
  x265 \
  ffmpeg

printf '\n✔ Multimedia codec setup complete.\n'
