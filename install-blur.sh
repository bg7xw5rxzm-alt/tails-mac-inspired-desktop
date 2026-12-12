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
command -v gnome-extensions >/dev/null 2>&1 || fail "gnome-extensions is required."

[[ ":${XDG_CURRENT_DESKTOP:-}:" == *":GNOME:"* || "${XDG_SESSION_DESKTOP:-}" == gnome* ]] ||
  fail "Run this installer from a GNOME desktop session."
[[ -d "${HOME}/Persistent" && -w "${HOME}/Persistent" ]] ||
  fail "Tails Persistent Storage is not available at ~/Persistent."
[[ -d "$(dirname "$0")/themes/BlurredPanels" ]] ||
  fail "Blur theme data is missing."
[[ ! -e "$BACKUP_DIR" ]] ||
  fail "Blur theme is already installed or a backup exists. Run ./uninstall-blur.sh first."
gnome-extensions list | grep -Fx "$USER_THEME_UUID" >/dev/null ||
  fail "The GNOME User Themes extension is not installed."

mkdir -p "${HOME}/.themes"
mkdir -m 700 "$BACKUP_DIR"
old_theme=$(gsettings get org.gnome.shell.extensions.user-theme name)
printf '%s\n' "$old_theme" > "$BACKUP_DIR/previous-theme"

cp -R "$(dirname "$0")/themes/BlurredPanels" "$THEME_DIR"
gnome-extensions enable "$USER_THEME_UUID"
gsettings set org.gnome.shell.extensions.user-theme name "$THEME_NAME"

printf 'Blurred panel theme applied. Run ./uninstall-blur.sh to restore the previous theme.\n'
