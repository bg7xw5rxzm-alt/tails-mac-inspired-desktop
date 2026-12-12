#!/usr/bin/env bash
set -Eeuo pipefail

readonly DOCK_UUID="dash-to-dock@micxgx.gmail.com"
readonly BACKUP_DIR="${HOME}/Persistent/.tails-mac-inspired-desktop"
readonly BACKUP_VALUES="${BACKUP_DIR}/dconf-values"
readonly DOCK_WAS_ENABLED="${BACKUP_DIR}/dock-was-enabled"
readonly WALLPAPER="${BACKUP_DIR}/aurora.svg"

readonly -a DCONF_KEYS=(
  "/org/gnome/desktop/interface/color-scheme"
  "/org/gnome/desktop/wm/preferences/button-layout"
  "/org/gnome/desktop/background/picture-uri"
  "/org/gnome/desktop/background/picture-uri-dark"
  "/org/gnome/desktop/background/picture-options"
  "/org/gnome/shell/extensions/dash-to-dock/dock-position"
  "/org/gnome/shell/extensions/dash-to-dock/dock-fixed"
  "/org/gnome/shell/extensions/dash-to-dock/autohide"
  "/org/gnome/shell/extensions/dash-to-dock/dash-max-icon-size"
  "/org/gnome/shell/extensions/dash-to-dock/show-apps-at-top"
)

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

for command_name in dconf gnome-extensions; do
  command -v "$command_name" >/dev/null 2>&1 || fail "Required command not found: $command_name"
done

[[ -f "${BACKUP_DIR}/.managed-by-tails-mac-inspired-desktop" ]] ||
  fail "No installation backup found at $BACKUP_DIR."
[[ -f "$BACKUP_VALUES" && -f "$DOCK_WAS_ENABLED" ]] ||
  fail "Backup is incomplete; do not remove $BACKUP_DIR."

mapfile -t values < "$BACKUP_VALUES"
[[ ${#values[@]} -eq ${#DCONF_KEYS[@]} ]] ||
  fail "Backup has an unexpected format; do not remove $BACKUP_DIR."

for index in "${!DCONF_KEYS[@]}"; do
  if [[ -z "${values[$index]}" ]]; then
    dconf reset "${DCONF_KEYS[$index]}" ||
      fail "Could not restore ${DCONF_KEYS[$index]}; backup retained."
  else
    dconf write "${DCONF_KEYS[$index]}" "${values[$index]}" ||
      fail "Could not restore ${DCONF_KEYS[$index]}; backup retained."
  fi
done

if [[ $(<"$DOCK_WAS_ENABLED") == no ]]; then
  gnome-extensions disable "$DOCK_UUID" ||
    fail "Settings were restored, but the Dock extension could not be disabled; backup retained."
elif [[ $(<"$DOCK_WAS_ENABLED") != yes ]]; then
  fail "Backup contains an invalid extension state; backup retained."
fi

rm -f "$BACKUP_VALUES" "$DOCK_WAS_ENABLED" "$WALLPAPER" \
  "${BACKUP_DIR}/.managed-by-tails-mac-inspired-desktop"
rmdir "$BACKUP_DIR" 2>/dev/null || true
printf 'Previous desktop settings restored.\n'
