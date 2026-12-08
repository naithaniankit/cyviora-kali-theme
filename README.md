# CYVIORA Kali Theme v1.1 — All Users Edition

This version configures existing local users and sets defaults for accounts created later.

## Install

Extract the ZIP, open a terminal in the extracted directory, and run:

```bash
chmod +x install-all-users.sh
sudo ./install-all-users.sh
```

Use `sudo` because the installer writes to `/etc/skel`, `/etc/xdg`, and `/var/backups`.

## What it configures

- ZSH prompt for existing local users with homes under `/home/*` and `/root`
- `/etc/skel/.zshrc` so future users receive the prompt at account creation
- QTerminal settings for existing users and `/etc/skel` defaults
- XFCE default theme files for new user sessions
- Current invoking desktop user's XFCE theme (when run from a graphical session with `sudo`)

Prompt appearance:
- orange frame and connector
- bold purple username and hostname, separated by orange pumpkin
- cyan current directory
- purple `$`

QTerminal defaults:
- Kali-Dark colour scheme
- Monospace, 17 pt
- 5 px margin
- 5% transparency
- Bold intense text

## Backups

Backups are stored under:

```text
/var/backups/cyviora-kali-theme/<timestamp>/
```

The installer backs up existing `/etc/skel` files and each existing user's `.zshrc` and QTerminal config before changing them.

## Important limitations

- Future users receive `/etc/skel` files when their account is created. If an account already exists before this installer runs, it is configured by the existing-user pass.
- Existing per-user XFCE settings can override `/etc/xdg` defaults. The installer applies the window/GTK theme to the invoking desktop user only; other existing users may need to select `Kali-Orange-Dark` and `Kali-Dark` in their own XFCE session.
- The target system needs Kali XFCE, QTerminal, ZSH, and the named Kali theme assets installed.
- The installer does not change Linux usernames, hostnames, shells, or passwords.
- This release is intended for Kali Linux with XFCE and QTerminal. Test on a backup/non-production system first.

UNBOLD OUTPUT CONTANT PAST TERMINAL - sed -i 's/^BoldIntense=true/BoldIntense=false/' ~/.config/qterminal.org/qterminal.ini
