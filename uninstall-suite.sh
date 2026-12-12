#!/usr/bin/env bash
set -Eeuo pipefail

readonly BACKUP_DIR="${HOME}/Persistent/.tails-mac-inspired-desktop-suite"
readonly GTK_DIR="${HOME}/.themes"
readonly ICON_DIR="${HOME}/.local/share/icons"
readonly ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

command -v dconf >/dev/null 2>&1 || fail "dconf is required."
[[ -d "$BACKUP_DIR" ]] || fail "No complete-suite backup was found."

for path in \
  /org/gnome/desktop/interface/ \
  /org/gnome/desktop/wm/preferences/ \
  /org/gnome/shell/extensions/dash-to-dock/ \
  /org/gnome/shell/extensions/just-perfection/; do
  name=$(printf '%s' "$path" | tr '/ ' '_')
  [[ -f "$BACKUP_DIR/${name}.dconf" ]] ||
    fail "Backup is incomplete. Missing $BACKUP_DIR/${name}.dconf"
  dconf load "$path" < "$BACKUP_DIR/${name}.dconf"
done

bash "${ROOT_DIR}/vendor/WhiteSur-gtk-theme/install.sh" \
  -d "$GTK_DIR" -r theme
bash "${ROOT_DIR}/vendor/WhiteSur-icon-theme/install.sh" \
  -d "$ICON_DIR" -r
rm -rf "$ICON_DIR/WhiteSur-cursors"
rmdir "$BACKUP_DIR" 2>/dev/null || true

printf 'The complete-suite settings and user assets were restored.\n'
