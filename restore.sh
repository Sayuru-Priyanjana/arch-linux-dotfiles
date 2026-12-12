#!/usr/bin/env bash
# Restore configuration on a fresh Arch install.
# Best run from a TTY (Ctrl+Alt+F3) while NOT logged into Plasma,
# otherwise Plasma may overwrite restored files on logout.
#
# Usage: ./restore.sh            -> install packages + restore configs
#        ./restore.sh --no-pkgs  -> restore configs only
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
PKG="$DIR/packages"

if [[ "${1:-}" != "--no-pkgs" ]]; then
  echo ">> Installing official packages"
  sudo pacman -Syu --needed - < "$PKG/pacman.txt"

  if ! command -v yay >/dev/null; then
    echo ">> Installing yay"
    sudo pacman -S --needed git base-devel
    tmp=$(mktemp -d); git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay"
    (cd "$tmp/yay" && makepkg -si --noconfirm); rm -rf "$tmp"
  fi

  echo ">> Installing AUR packages"
  [[ -s "$PKG/aur.txt" ]] && yay -S --needed - < "$PKG/aur.txt" || true

  [[ -s "$PKG/flatpak.txt" ]] && xargs -r flatpak install -y flathub < "$PKG/flatpak.txt" || true

  if command -v code >/dev/null && [[ -s "$PKG/vscode-extensions.txt" ]]; then
    echo ">> Installing VS Code extensions"
    while read -r ext; do code --install-extension "$ext" || true; done < "$PKG/vscode-extensions.txt"
  fi
fi

echo ">> Backing up existing configs to ~/.config-pre-restore-$(date +%F)"
BK="$HOME/.config-pre-restore-$(date +%F)"
mkdir -p "$BK"
(cd "$DIR/home" && find . -mindepth 1 -maxdepth 3 -type f) | while read -r f; do
  [[ -e "$HOME/$f" ]] && { mkdir -p "$BK/$(dirname "$f")"; cp -a "$HOME/$f" "$BK/$f"; }
done

echo ">> Restoring configs into \$HOME"
cp -a "$DIR/home/." "$HOME/"

echo ">> Re-enabling user services"
[[ -s "$PKG/systemd-user-enabled.txt" ]] && xargs -r systemctl --user enable < "$PKG/systemd-user-enabled.txt" 2>/dev/null || true

echo
echo ">> Done. Log out and back in (or reboot)."
echo "   System services you had enabled are listed in packages/systemd-system-enabled.txt"
echo "   (enable the ones you need: sudo systemctl enable <name>)"
