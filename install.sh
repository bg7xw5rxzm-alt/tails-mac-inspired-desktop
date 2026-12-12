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
STAGING_DIR=""

cleanup_staging() {
  if [[ -n "$STAGING_DIR" && -d "$STAGING_DIR" ]]; then
    rm -f "$STAGING_DIR/dconf-values" "$STAGING_DIR/dock-was-enabled" \
      "$STAGING_DIR/aurora.svg" "$STAGING_DIR/.managed-by-tails-mac-inspired-desktop"
    rmdir "$STAGING_DIR" 2>/dev/null || true
  fi
}
trap cleanup_staging EXIT

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

has_schema_key() {
  local schema=$1 key=$2
  gsettings list-keys "$schema" | grep -Fx "$key" >/dev/null
}

gvariant_string() {
  local value=$1
  value=${value//\\/\\\\}
  value=${value//\'/\\\'}
  printf "'%s'" "$value"
}

restore_settings() {
  local index value
  local -a values=()

  [[ -f "$BACKUP_VALUES" ]] || return 1
  mapfile -t values < "$BACKUP_VALUES"
  [[ ${#values[@]} -eq ${#DCONF_KEYS[@]} ]] || return 1

  for index in "${!DCONF_KEYS[@]}"; do
    value=${values[$index]}
    if [[ -z "$value" ]]; then
      dconf reset "${DCONF_KEYS[$index]}" || return 1
    else
      dconf write "${DCONF_KEYS[$index]}" "$value" || return 1
    fi
  done

  if [[ $(<"$DOCK_WAS_ENABLED") == no ]]; then
    gnome-extensions disable "$DOCK_UUID" || return 1
  fi
}

rollback_on_error() {
  local status=$?
  trap - ERR
  if [[ -f "$BACKUP_VALUES" ]]; then
    if ! restore_settings; then
      printf 'Installation failed; automatic rollback was incomplete. Keep %s and run ./uninstall.sh.\n' "$BACKUP_DIR" >&2
      exit "$status"
    fi
  fi
  printf 'Installation failed; the saved desktop settings were restored.\n' >&2
  exit "$status"
}

for command_name in dconf gsettings gnome-extensions gnome-shell; do
  command -v "$command_name" >/dev/null 2>&1 || fail "Required command not found: $command_name"
done

[[ ":${XDG_CURRENT_DESKTOP:-}:" == *":GNOME:"* || "${XDG_SESSION_DESKTOP:-}" == gnome* ]] ||
  fail "Run this installer from a GNOME desktop session."

[[ -d "${HOME}/Persistent" && -w "${HOME}/Persistent" ]] ||
  fail "Tails Persistent Storage is not available at ~/Persistent. Enable it before installing."

[[ ! -e "$BACKUP_DIR" ]] ||
  fail "A backup already exists at $BACKUP_DIR. Run ./uninstall.sh before reinstalling."

gsettings list-schemas | grep -Fx "org.gnome.desktop.interface" >/dev/null ||
  fail "GNOME desktop settings are unavailable."
gsettings list-schemas | grep -Fx "org.gnome.desktop.wm.preferences" >/dev/null ||
  fail "GNOME window-manager settings are unavailable."
gsettings list-schemas | grep -Fx "org.gnome.desktop.background" >/dev/null ||
  fail "GNOME background settings are unavailable."
gsettings list-schemas | grep -Fx "org.gnome.shell.extensions.dash-to-dock" >/dev/null ||
  fail "Dash to Dock is not installed. Install it through a Tails-supported package mechanism, then retry."

for schema_key in \
  "org.gnome.desktop.interface color-scheme" \
  "org.gnome.desktop.wm.preferences button-layout" \
  "org.gnome.desktop.background picture-uri" \
  "org.gnome.desktop.background picture-uri-dark" \
  "org.gnome.desktop.background picture-options" \
  "org.gnome.shell.extensions.dash-to-dock dock-position" \
  "org.gnome.shell.extensions.dash-to-dock dock-fixed" \
  "org.gnome.shell.extensions.dash-to-dock autohide" \
  "org.gnome.shell.extensions.dash-to-dock dash-max-icon-size" \
  "org.gnome.shell.extensions.dash-to-dock show-apps-at-top"; do
  read -r schema key <<< "$schema_key"
  has_schema_key "$schema" "$key" || fail "Unsupported GNOME setting: $schema $key"
done

gnome-extensions list | grep -Fx "$DOCK_UUID" >/dev/null ||
  fail "Dash to Dock's expected extension ID was not found. Check the installed extension version."

STAGING_DIR=$(mktemp -d "${HOME}/Persistent/.tails-mac-inspired-desktop.XXXXXX")
chmod 700 "$STAGING_DIR"
cp "$(dirname "$0")/assets/aurora.svg" "$STAGING_DIR/aurora.svg"
umask 077
: > "$STAGING_DIR/dconf-values"
for key in "${DCONF_KEYS[@]}"; do
  value=$(dconf read "$key") || fail "Could not back up $key"
  printf '%s\n' "$value" >> "$STAGING_DIR/dconf-values"
done

if gnome-extensions list --enabled | grep -Fx "$DOCK_UUID" >/dev/null; then
  printf 'yes\n' > "$STAGING_DIR/dock-was-enabled"
else
  printf 'no\n' > "$STAGING_DIR/dock-was-enabled"
fi
printf '1\n' > "$STAGING_DIR/.managed-by-tails-mac-inspired-desktop"
mv "$STAGING_DIR" "$BACKUP_DIR"
STAGING_DIR=""

trap rollback_on_error ERR

dconf write "/org/gnome/desktop/interface/color-scheme" "'prefer-dark'"
dconf write "/org/gnome/desktop/wm/preferences/button-layout" "'close,minimize,maximize:'"
dconf write "/org/gnome/desktop/background/picture-uri" "$(gvariant_string "file://${WALLPAPER}")"
dconf write "/org/gnome/desktop/background/picture-uri-dark" "$(gvariant_string "file://${WALLPAPER}")"
dconf write "/org/gnome/desktop/background/picture-options" "'zoom'"
dconf write "/org/gnome/shell/extensions/dash-to-dock/dock-position" "'BOTTOM'"
dconf write "/org/gnome/shell/extensions/dash-to-dock/dock-fixed" "true"
dconf write "/org/gnome/shell/extensions/dash-to-dock/autohide" "false"
dconf write "/org/gnome/shell/extensions/dash-to-dock/dash-max-icon-size" "48"
dconf write "/org/gnome/shell/extensions/dash-to-dock/show-apps-at-top" "true"

if [[ $(<"$DOCK_WAS_ENABLED") == no ]]; then
  gnome-extensions enable "$DOCK_UUID"
fi

trap - ERR
printf 'Tails desktop style applied. Settings and rollback data are in %s.\n' "$BACKUP_DIR"
printf 'To restore the previous appearance, run ./uninstall.sh.\n'
