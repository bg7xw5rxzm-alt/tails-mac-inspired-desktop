#!/usr/bin/env bash
set -Eeuo pipefail

readonly THEME_NAME="TailsBlurredPanels"
readonly THEME_DIR="${HOME}/.themes/${THEME_NAME}"
readonly BACKUP_DIR="${HOME}/Persistent/.tails-mac-inspired-desktop-blur"
readonly USER_THEME_UUID="user-theme@gnome-shell-extensions.gcampax.github.com"

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

command -v gsettings >/dev/null 2>&1 || fail "gsettings is required."
[[ -f "$BACKUP_DIR/previous-theme" ]] ||
  fail "No blur-theme backup was found."

previous_theme=$(cat "$BACKUP_DIR/previous-theme")
gsettings set org.gnome.shell.extensions.user-theme name "$previous_theme"
rm -rf "$THEME_DIR"
rm -f "$BACKUP_DIR/previous-theme"
rmdir "$BACKUP_DIR" 2>/dev/null || true

printf 'Previous GNOME Shell theme restored.\n'
