#!/bin/bash
# fw12tab-niri — local / non-AUR installer.
# Builds the tablet-switch reader, installs files, and sets up the systemd
# tablet-switch bind service. Then run `fw12tab-niri setup` as your user.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="${PREFIX:-/usr}"
PKG=fw12tab-niri

echo "==> Installing dependencies"
sudo pacman -S --needed --noconfirm bash iio-sensor-proxy jq squeekboard libnotify systemd gcc

echo "==> Building the tablet-mode switch reader (C)"
cc -O2 -o "$REPO_DIR/lib/tabletmode" "$REPO_DIR/lib/tabletmode.c"

echo "==> Installing files into $PREFIX"
sudo install -Dm755 "$REPO_DIR/bin/fw12tab-niri"  "$PREFIX/bin/fw12tab-niri"
sudo install -Dm755 "$REPO_DIR/lib/tabletmode"    "$PREFIX/lib/$PKG/tabletmode"
sudo install -Dm755 "$REPO_DIR/system/fw12tab-niri-bind-tablet-switch" "$PREFIX/lib/$PKG/bind-tablet-switch"
sudo install -Dm644 "$REPO_DIR/system/fw12tab-niri-tablet-switch.service" "$PREFIX/lib/systemd/system/fw12tab-niri-tablet-switch.service"
sudo install -Dm755 "$REPO_DIR/system/fw12tab-niri-tablet-switch-sleep" "$PREFIX/lib/systemd/system-sleep/fw12tab-niri-tablet-switch"
sudo install -Dm644 "$REPO_DIR/system/fw12tab-niri-tablet.conf" "/etc/mkinitcpio.conf.d/fw12tab-niri-tablet.conf"
sudo install -Dm644 "$REPO_DIR/niri/fw12tab-niri.kdl" "$PREFIX/share/$PKG/fw12tab-niri.kdl"
sudo install -Dm644 "$REPO_DIR/README.md"  "$PREFIX/share/doc/$PKG/README.md"
sudo install -Dm644 "$REPO_DIR/LICENSE"    "$PREFIX/share/licenses/$PKG/LICENSE"

echo "==> Enabling the tablet-switch bind service"
sudo systemctl daemon-reload
sudo systemctl enable --now fw12tab-niri-tablet-switch.service

echo "==> Rebuilding initramfs (loads pinctrl_tigerlake early)"
sudo mkinitcpio -P || echo "    (mkinitcpio failed — rerun manually if you use a different initramfs)"

id -nG | tr ' ' '\n' | grep -qx input || {
  echo "==> Adding $USER to the 'input' group (needed to read the tablet switch)"
  sudo usermod -aG input "$USER"
  echo "    NOTE: log out and back in for the group change to take effect."
}

echo
echo "==> Done. Wire up niri:  fw12tab-niri setup"
echo "    Then re-login (or start the daemons now):"
echo "    fw12tab-niri tablet-watch & fw12tab-niri autorotate & fw12tab-niri focus-watch &"
