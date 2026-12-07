#!/usr/bin/env bash
# Use Nautilus instead of Omarchy's Folio: folders, the Open/Save dialog
# and the theme's Yaru icons (Folio's switch dropped them). Bump to re-run: v1
set -euo pipefail

xdg-mime default org.gnome.Nautilus.desktop inode/directory

portals="$HOME/.config/xdg-desktop-portal/hyprland-portals.conf"
if [[ -f $portals ]] && grep -q '^org\.freedesktop\.impl\.portal\.FileChooser=folio' "$portals"; then
  sed --follow-symlinks -i '/^org\.freedesktop\.impl\.portal\.FileChooser=folio/d' "$portals"
  systemctl --user try-restart xdg-desktop-portal.service || true
fi

icons=$(cat "$HOME/.local/state/omarchy/current/theme/icons.theme" 2>/dev/null || true)
if [[ -n $icons && -d /usr/share/icons/$icons && -n ${DBUS_SESSION_BUS_ADDRESS:-} ]]; then
  gsettings set org.gnome.desktop.interface icon-theme "$icons"
fi
