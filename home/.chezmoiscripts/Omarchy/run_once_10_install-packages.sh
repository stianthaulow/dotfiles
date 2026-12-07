#!/usr/bin/env bash
set -eu

PACKAGES_TO_INSTALL=(
  bitwarden
  espanso-wayland
  kanata-bin
  7zip
  git-lfs
  resvg
  ueberzugpp
  yazi
  nautilus
  nautilus-python
  sushi
  yaru-icon-theme
)

missing=()
for pkg in "${PACKAGES_TO_INSTALL[@]}"; do
  if ! yay -Qq "$pkg" &>/dev/null; then
    missing+=("$pkg")
  fi
done

if ((${#missing[@]})); then
  echo "Installing: ${missing[*]}"
  yay -S --noconfirm --needed -- "${missing[@]}"
fi
