# Third-party components

## GNOME panel blur adaptation

The directory `themes/BlurredPanels` adapts the MIT-licensed GNOME Shell popup styling from:

- Project: https://github.com/michielvha/gnome-panel-blur-theme
- Author: Michiel Van Haegenborgh
- License: MIT

The copied CSS was reduced and adapted for this project. The original MIT license is included beside the theme.

## Not ported

The following projects were reviewed but were not automatically copied into Tails:

- Gnomintosh - MIT, but its installer clones and installs multiple third-party themes, cursors, fonts, and wallpapers and uses distro package workflows. It may include assets with separate terms.
- macOS Theme for Linux - MIT wrapper, but it uses `sudo`, package-manager operations, and includes official macOS wallpapers/sounds and third-party cursor assets.

## Packaged open-source suite components

The `vendor/` directory contains complete source distributions of these projects:

- WhiteSur GTK theme - MIT
- WhiteSur icon theme - GPL-3.0
- WhiteSur cursor theme - GPL-3.0

The `presets/gnomintosh.dconf` file is adapted from Gnomintosh (MIT). Gnomintosh's proprietary-unclear SF Pro font and macOS wallpaper images are not copied. The suite therefore preserves open-source/theme licensing while excluding those known assets.

No Apple or macOS trademarks, logos, proprietary wallpapers, fonts, or sounds are intentionally included in this repository.
