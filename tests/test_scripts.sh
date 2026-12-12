#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
TEST_DIR=$(mktemp -d)
trap 'rm -rf "$TEST_DIR"' EXIT

mkdir -p "$TEST_DIR/bin"
export HOME="$TEST_DIR/home"
export XDG_CURRENT_DESKTOP="GNOME"
export TEST_LOG="$TEST_DIR/commands.log"
export PATH="$TEST_DIR/bin:$PATH"
: > "$TEST_LOG"

cat > "$TEST_DIR/bin/gsettings" <<'MOCK'
#!/usr/bin/env bash
case "$1" in
  get)
    printf "'Adwaita'\n"
    ;;
  set)
    printf 'gsettings %s\n' "$*" >> "$TEST_LOG"
    ;;
  list-schemas)
    printf '%s\n' org.gnome.desktop.interface org.gnome.desktop.wm.preferences \
      org.gnome.desktop.background
    [[ ${MOCK_MISSING_DOCK:-0} == 1 ]] || echo org.gnome.shell.extensions.dash-to-dock
    ;;
  list-keys)
    case "$2" in
      org.gnome.desktop.interface) echo color-scheme ;;
      org.gnome.desktop.wm.preferences) echo button-layout ;;
      org.gnome.desktop.background) printf '%s\n' picture-uri picture-uri-dark picture-options ;;
      org.gnome.shell.extensions.dash-to-dock)
        printf '%s\n' dock-position dock-fixed autohide dash-max-icon-size show-apps-at-top
        ;;
      *) exit 1 ;;
    esac
    ;;
  *) exit 1 ;;
esac
MOCK

cat > "$TEST_DIR/bin/dconf" <<'MOCK'
#!/usr/bin/env bash
printf 'dconf %s\n' "$*" >> "$TEST_LOG"
case "$1 $2" in
  "read /org/gnome/desktop/interface/color-scheme") echo "'default'" ;;
  "read /org/gnome/desktop/wm/preferences/button-layout") echo "'appmenu:minimize,maximize,close'" ;;
  "read /org/gnome/desktop/background/picture-uri") echo "'file:///old/wallpaper.svg'" ;;
  "read /org/gnome/desktop/background/picture-uri-dark") exit 0 ;;
  "read /org/gnome/desktop/background/picture-options") echo "'zoom'" ;;
  "read /org/gnome/shell/extensions/dash-to-dock/dock-position") echo "'LEFT'" ;;
  "read /org/gnome/shell/extensions/dash-to-dock/dock-fixed") echo "false" ;;
  "read /org/gnome/shell/extensions/dash-to-dock/autohide") echo "true" ;;
  "read /org/gnome/shell/extensions/dash-to-dock/dash-max-icon-size") echo "32" ;;
  "read /org/gnome/shell/extensions/dash-to-dock/show-apps-at-top") echo "false" ;;
  write*)
    if [[ ${MOCK_FAIL_THEME_WRITE:-0} == 1 && "$3" == "'prefer-dark'" ]]; then
      exit 1
    fi
    exit 0
    ;;
  reset*) exit 0 ;;
  *) exit 1 ;;
esac
MOCK

cat > "$TEST_DIR/bin/gnome-extensions" <<'MOCK'
#!/usr/bin/env bash
printf 'gnome-extensions %s\n' "$*" >> "$TEST_LOG"
case "$1" in
  list)
    if [[ "$2" == --enabled ]]; then
      exit 0
    fi
    echo dash-to-dock@micxgx.gmail.com
    echo user-theme@gnome-shell-extensions.gcampax.github.com
    ;;
  enable|disable) exit 0 ;;
  *) exit 1 ;;
esac
MOCK

cat > "$TEST_DIR/bin/gnome-shell" <<'MOCK'
#!/usr/bin/env bash
echo "GNOME Shell 48.0"
MOCK

chmod +x "$TEST_DIR/bin/"*

if bash "$ROOT/install.sh" >"$TEST_DIR/no-persistence.out" 2>&1; then
  echo "Installer unexpectedly accepted a missing Persistent folder." >&2
  exit 1
fi
[[ ! -e "$HOME/Persistent/.tails-mac-inspired-desktop" ]]
[[ ! -s "$TEST_LOG" ]]

mkdir -p "$HOME/Persistent"
if MOCK_MISSING_DOCK=1 bash "$ROOT/install.sh" >"$TEST_DIR/no-dock.out" 2>&1; then
  echo "Installer unexpectedly accepted a missing Dash to Dock schema." >&2
  exit 1
fi
[[ ! -e "$HOME/Persistent/.tails-mac-inspired-desktop" ]]
[[ ! -s "$TEST_LOG" ]]

if MOCK_FAIL_THEME_WRITE=1 bash "$ROOT/install.sh" >"$TEST_DIR/rollback.out" 2>&1; then
  echo "Installer unexpectedly succeeded after a simulated setting failure." >&2
  exit 1
fi
grep -Fq "saved desktop settings were restored" "$TEST_DIR/rollback.out"
bash "$ROOT/uninstall.sh"

bash "$ROOT/install.sh"
[[ -f "$HOME/Persistent/.tails-mac-inspired-desktop/.managed-by-tails-mac-inspired-desktop" ]]
grep -Fq "dock-position 'BOTTOM'" "$TEST_LOG"
grep -Fq "button-layout 'close,minimize,maximize:'" "$TEST_LOG"
grep -Fq "gnome-extensions enable dash-to-dock@micxgx.gmail.com" "$TEST_LOG"

bash "$ROOT/uninstall.sh"
[[ ! -e "$HOME/Persistent/.tails-mac-inspired-desktop" ]]
grep -Fq "dconf write /org/gnome/desktop/wm/preferences/button-layout 'appmenu:minimize,maximize,close'" "$TEST_LOG"
grep -Fq "dconf reset /org/gnome/desktop/background/picture-uri-dark" "$TEST_LOG"
grep -Fq "gnome-extensions disable dash-to-dock@micxgx.gmail.com" "$TEST_LOG"

bash "$ROOT/install-blur.sh"
[[ -d "$HOME/.themes/TailsBlurredPanels" ]]
[[ -f "$HOME/Persistent/.tails-mac-inspired-desktop-blur/previous-theme" ]]
grep -Fq "gsettings set org.gnome.shell.extensions.user-theme name TailsBlurredPanels" "$TEST_LOG"

bash "$ROOT/uninstall-blur.sh"
[[ ! -e "$HOME/.themes/TailsBlurredPanels" ]]
[[ ! -e "$HOME/Persistent/.tails-mac-inspired-desktop-blur" ]]
grep -Fq "gsettings set org.gnome.shell.extensions.user-theme name 'Adwaita'" "$TEST_LOG"

printf 'Installer and uninstaller mock tests passed.\n'
