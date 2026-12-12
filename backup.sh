#!/usr/bin/env bash
# Back up Arch + KDE Plasma configuration (no personal data, no secrets).
# Usage: ./backup.sh        -> refreshes ./home and ./packages next to this script
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="$DIR/home"
PKG="$DIR/packages"
mkdir -p "$DEST" "$PKG"

# ---- Paths relative to $HOME to back up -------------------------------------
PATHS=(
  # Shell
  .bashrc .bash_profile .bash_logout .gitconfig .gtkrc-2.0
  .config/starship.toml .config/fastfetch

  # KDE Plasma core settings
  .config/kdeglobals .config/kwinrc .config/kwinoutputconfig.json
  .config/kglobalshortcutsrc .config/khotkeysrc .config/kcminputrc
  .config/plasma-org.kde.plasma.desktop-appletsrc .config/plasmashellrc
  .config/plasmarc .config/plasmanotifyrc .config/plasma-localerc
  .config/plasmaparc .config/krunnerrc .config/kscreenlockerrc
  .config/ksmserverrc .config/ksplashrc .config/kaccessrc
  .config/powerdevilrc .config/powermanagementprofilesrc
  .config/kded6rc .config/kdedefaults .config/kmenueditrc
  .config/auroraerc .config/breezerc .config/spectaclerc
  .config/systemmonitorrc .config/trashrc .config/baloofilerc
  .config/bluedevilglobalrc .config/ktimezonedrc
  .config/Kvantum .config/panel-colorizer .config/autostart
  .config/gtk-3.0 .config/gtk-4.0 .config/xsettingsd .config/fontconfig

  # KDE apps
  .config/dolphinrc .config/konsolerc .config/gwenviewrc .config/kwalletrc
  .local/share/konsole .local/share/kxmlgui5 .local/share/dolphin
  .local/share/user-places.xbel

  # Themes, widgets, icons, wallpapers (downloaded via "Get New...")
  .local/share/plasma .local/share/aurorae .local/share/color-schemes
  .local/share/icons .icons .local/share/wallpapers .local/share/applications

  # Other apps
  .config/mimeapps.list .config/user-dirs.dirs .config/user-dirs.locale
  .config/easyeffects .local/share/easyeffects .config/Mousepad .config/l3afpad
  .config/yay
  ".config/Code - OSS/User/settings.json"
  ".config/Code - OSS/User/keybindings.json"
  ".config/Code - OSS/User/snippets"
)

echo ">> Copying config files"
cd "$HOME"
for p in "${PATHS[@]}"; do
  [[ -e "$p" ]] || continue
  mkdir -p "$DEST/$(dirname "$p")"
  rm -rf "$DEST/$p"
  cp -a "$p" "$DEST/$p"
done

echo ">> Saving package lists"
pacman -Qqen > "$PKG/pacman.txt"          # official repo packages you installed
pacman -Qqem | grep -vE -- '-debug$|^yay(-git|-bin)?$' > "$PKG/aur.txt" || true   # AUR packages (yay installed separately)
command -v flatpak >/dev/null && flatpak list --app --columns=application > "$PKG/flatpak.txt" || true
command -v code >/dev/null && code --list-extensions > "$PKG/vscode-extensions.txt" 2>/dev/null || true
systemctl list-unit-files --state=enabled --no-legend | awk '{print $1}' > "$PKG/systemd-system-enabled.txt"
systemctl --user list-unit-files --state=enabled --no-legend | awk '{print $1}' > "$PKG/systemd-user-enabled.txt"

echo ">> Done. Backup is in: $DIR"
du -sh "$DEST" "$PKG"
