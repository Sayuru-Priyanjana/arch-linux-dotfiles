# Arch + KDE Plasma dotfiles

Backs up desktop settings, themes, widgets, shell config and package lists, so a fresh install doesn't need to be set up by hand. It does **not** back up personal data or secrets.

## Back up (run whenever you change settings)
    ./backup.sh

## Restore on a new install
1. Install Arch + KDE Plasma and create your user.
2. Copy this folder over (USB, or `git clone` from your private repo).
3. At the login screen, press **Ctrl+Alt+F3** and log in on the TTY. Don't log into Plasma first.
4. Run `./restore.sh` (or `./restore.sh --no-pkgs` to restore configs only).
5. Reboot.

## What is NOT included (copy these yourself, securely)
- `~/.ssh` keys, `~/.git-credentials`, `~/.kube/config`, `~/.docker/config.json`
- VPN profiles (`~/.config/pritunl`) and KDE Connect pairing keys
- Browser and Teams profiles (sign in again to sync)
- KWallet saved passwords
- System-level files in `/etc` (enabled services are listed in `packages/`)
