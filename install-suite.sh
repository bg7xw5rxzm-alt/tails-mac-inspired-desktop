#!/usr/bin/env bash
set -Eeuo pipefail

readonly BACKUP_DIR="${HOME}/Persistent/.tails-mac-inspired-desktop-suite"
readonly GTK_DIR="${HOME}/.themes"
readonly ICON_DIR="${HOME}/.local/share/icons"
readonly CURSOR_DIR="${HOME}/.local/share/icons"
readonly ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

for command_name in dconf gsettings bash; do
  command -v "$command_name" >/dev/null 2>&1 || fail "Required command not found: $command_name"
done

[[ ":${XDG_CURRENT_DESKTOP:-}:" == *":GNOME:"* || "${XDG_SESSION_DESKTOP:-}" == gnome* ]] ||
  fail "Run this installer from a GNOME desktop session."
[[ -d "${HOME}/Persistent" && -w "${HOME}/Persistent" ]] ||
  fail "Tails Persistent Storage is not available at ~/Persistent."
[[ ! -e "$BACKUP_DIR" ]] ||
  fail "The complete suite is already installed or a backup exists. Run ./uninstall-suite.sh first."

for vendor_path in \
  "${ROOT_DIR}/vendor/WhiteSur-gtk-theme/install.sh" \
  "${ROOT_DIR}/vendor/WhiteSur-icon-theme/install.sh" \
  "${ROOT_DIR}/vendor/WhiteSur-cursors/install.sh" \
  "${ROOT_DIR}/presets/gnomintosh.dconf"; do
  [[ -f "$vendor_path" ]] || fail "Missing packaged component: $vendor_path"
done

mkdir -m 700 "$BACKUP_DIR"
for path in \
  /org/gnome/desktop/interface/ \
  /org/gnome/desktop/wm/preferences/ \
  /org/gnome/shell/extensions/dash-to-dock/ \
  /org/gnome/shell/extensions/just-perfection/; do
  name=$(printf '%s' "$path" | tr '/ ' '_')
  dconf dump "$path" > "$BACKUP_DIR/${name}.dconf"
done

mkdir -p "$GTK_DIR" "$ICON_DIR" "$CURSOR_DIR"
bash "${ROOT_DIR}/vendor/WhiteSur-gtk-theme/install.sh" \
  -d "$GTK_DIR" -c Dark -t default -l
bash "${ROOT_DIR}/vendor/WhiteSur-icon-theme/install.sh" \
  -d "$ICON_DIR" -b
bash "${ROOT_DIR}/vendor/WhiteSur-cursors/install.sh"
dconf load / < "${ROOT_DIR}/presets/gnomintosh.dconf"

gsettings set org.gnome.desktop.interface gtk-theme 'WhiteSur-Dark'
gsettings set org.gnome.desktop.interface icon-theme 'WhiteSur-dark'
gsettings set org.gnome.desktop.interface cursor-theme 'WhiteSur-cursors'

printf 'Gnomintosh-style suite applied. Run ./uninstall-suite.sh to restore the saved desktop settings.\n'
