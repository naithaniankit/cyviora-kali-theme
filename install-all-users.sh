#!/usr/bin/env bash
set -euo pipefail

# CYVIORA Kali Theme v1.1 - All Users Edition
# Installs defaults for future accounts and configures existing local accounts.
# Run with: sudo ./install-all-users.sh

if [[ "${EUID}" -ne 0 ]]; then
  echo "Please run with sudo: sudo ./install-all-users.sh"
  exit 1
fi

MARKER="# >>> CYVIORA KALI THEME v1.1 >>>"
END_MARKER="# <<< CYVIORA KALI THEME v1.1 <<<"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_ROOT="/var/backups/cyviora-kali-theme/$STAMP"
SKEL="/etc/skel"

mkdir -p "$BACKUP_ROOT"
echo "Installing CYVIORA Kali Theme v1.1 for existing and future users..."

add_prompt_block() {
  local zshrc="$1"
  mkdir -p "$(dirname "$zshrc")"
  touch "$zshrc"

  if grep -Fq "$MARKER" "$zshrc"; then
    awk -v start="$MARKER" -v end="$END_MARKER" '
      $0 == start { skip=1; next }
      $0 == end { skip=0; next }
      !skip { print }
    ' "$zshrc" > "$zshrc.cyviora-tmp"
    mv "$zshrc.cyviora-tmp" "$zshrc"
  fi

  cat >> "$zshrc" <<'PROMPTBLOCK'
# >>> CYVIORA KALI THEME v1.1 >>>
# Dynamic two-line prompt: adapts to the current username, hostname and directory.
setopt PROMPT_SUBST
PROMPT='%F{214}┌──(%F{141}%B%n%F{214}🎃%F{141}%B%m%F{214})-[%F{51}%~%F{214}]%f
%F{214}└─%F{141}$ %f'
RPROMPT=''
# <<< CYVIORA KALI THEME v1.1 <<<
PROMPTBLOCK
}

configure_qterminal() {
  local ini="$1"
  mkdir -p "$(dirname "$ini")"
  if [[ ! -f "$ini" ]]; then
    cat > "$ini" <<'QTERM'
[General]
colorScheme=Kali-Dark
fontFamily=Monospace
fontSize=17
TerminalMargin=5
TerminalTransparency=5
BoldIntense=true
Term=xterm-256color
QTERM
  else
    set_ini_value() {
      local key="$1" value="$2"
      if grep -q "^${key}=" "$ini"; then
        sed -i "s|^${key}=.*|${key}=${value}|" "$ini"
      else
        if grep -q '^\[General\]' "$ini"; then
          sed -i "/^\[General\]/a ${key}=${value}" "$ini"
        else
          printf '\n[General]\n%s=%s\n' "$key" "$value" >> "$ini"
        fi
      fi
    }
    set_ini_value "colorScheme" "Kali-Dark"
    set_ini_value "fontFamily" "Monospace"
    set_ini_value "fontSize" "17"
    set_ini_value "TerminalMargin" "5"
    set_ini_value "TerminalTransparency" "5"
    set_ini_value "BoldIntense" "true"
  fi
}

# Backup /etc/skel before changing defaults for newly created users.
if [[ -f "$SKEL/.zshrc" ]]; then
  cp -a "$SKEL/.zshrc" "$BACKUP_ROOT/skel.zshrc"
fi
if [[ -f "$SKEL/.config/qterminal.org/qterminal.ini" ]]; then
  mkdir -p "$BACKUP_ROOT/skel-qterminal"
  cp -a "$SKEL/.config/qterminal.org/qterminal.ini" "$BACKUP_ROOT/skel-qterminal/qterminal.ini"
fi

# Set up /etc/skel so future users receive the theme when their account is created.
add_prompt_block "$SKEL/.zshrc"
configure_qterminal "$SKEL/.config/qterminal.org/qterminal.ini"

# Apply to existing home directories with a real .zshrc or normal home directory.
while IFS=: read -r username _ uid gid _ home shell; do
  [[ -n "$home" && -d "$home" ]] || continue
  [[ "$home" != "/" ]] || continue
  [[ "$username" != "nobody" ]] || continue

  # Avoid applying to system accounts with homes under /nonexistent or /var.
  if [[ "$home" == /home/* || "$home" == /root ]]; then
    user_backup="$BACKUP_ROOT/$username"
    mkdir -p "$user_backup"
    [[ ! -f "$home/.zshrc" ]] || cp -a "$home/.zshrc" "$user_backup/zshrc.backup"
    [[ ! -f "$home/.config/qterminal.org/qterminal.ini" ]] || {
      mkdir -p "$user_backup"
      cp -a "$home/.config/qterminal.org/qterminal.ini" "$user_backup/qterminal.ini.backup"
    }

    add_prompt_block "$home/.zshrc"
    configure_qterminal "$home/.config/qterminal.org/qterminal.ini"
    chown -R "$uid:$gid" "$home/.zshrc" "$home/.config/qterminal.org" 2>/dev/null || true
  fi
done < <(getent passwd)

# Provide XFCE defaults for new accounts. XFCE reads these defaults on first session
# when no per-user xfconf channel file exists yet.
XFCE_DEFAULTS="/etc/xdg/xfce4/xfconf/xfce-perchannel-xml"
mkdir -p "$XFCE_DEFAULTS"
for spec in "xfwm4:Kali-Orange-Dark" "xsettings:Kali-Dark"; do
  channel="${spec%%:*}"
  theme="${spec#*:}"
  file="$XFCE_DEFAULTS/$channel.xml"
  if [[ ! -f "$file" ]]; then
    if [[ "$channel" == "xfwm4" ]]; then
      cat > "$file" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Kali-Orange-Dark"/>
  </property>
</channel>
XML
    else
      cat > "$file" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Kali-Dark"/>
  </property>
</channel>
XML
    fi
  fi
done

# Apply XFCE decoration and GTK theme to the currently logged-in desktop user.
desktop_user="${SUDO_USER:-}"
if [[ -n "$desktop_user" && "$desktop_user" != "root" ]] && command -v xfconf-query >/dev/null 2>&1; then
  runuser -u "$desktop_user" -- xfconf-query -c xfwm4 -p /general/theme -s "Kali-Orange-Dark" 2>/dev/null || true
  runuser -u "$desktop_user" -- xfconf-query -c xsettings -p /Net/ThemeName -s "Kali-Dark" 2>/dev/null || true
fi

echo
echo "CYVIORA Kali Theme v1.1 installed."
echo "Future users: receive ZSH and QTerminal defaults from /etc/skel."
echo "Existing users: configured where home directories were found."
echo "XFCE defaults: installed for new user sessions; active sessions may need logout/login."
echo "Backups: $BACKUP_ROOT"
echo
echo "Note: user-specific XFCE settings already present may override system defaults."
