# Tails macOS-inspired desktop style

A reversible, user-level GNOME appearance profile for Tails. It places Dash to Dock at the bottom, moves window controls to the left, enables the dark color preference, and applies an original gradient wallpaper. The built-in GNOME top panel remains at the top.

This project is inspired by a general desktop layout; it does not include Apple logos, wallpapers, icons, or other Apple assets.

## Safety and compatibility

- The scripts do not use `sudo`, install packages, download files, change Tor or bridge settings, or modify firewall and system security settings.
- The Dock extension must already be installed using a Tails-supported package source. The installer checks for the expected Dash to Dock schema and extension ID and stops if they are missing.
- This targets a GNOME session with the `color-scheme` setting and the Dash to Dock settings listed by the installer. Tails releases can differ; unsupported settings cause a clear error before changes are made.
- Persistent Storage must be enabled and available as `~/Persistent`. Enable the Tails-supported persistence option for GNOME settings before installing if you want the appearance to survive a restart. The script keeps its backup and wallpaper in Persistent Storage.
- Only run this project from a trusted copy of the repository. Review the short scripts before running them.

## Install

1. Enable Tails Persistent Storage and, if your Tails release provides it, the supported option for retaining GNOME settings. Confirm that `~/Persistent` exists and is writable.
2. Install `gnome-shell-extension-dashtodock` through Tails' Additional Software feature if it is available for your release. This uses the configured signed package repository; do not download an unverified extension. Start or restart the GNOME session if required.
3. From this repository, run:

   ```sh
   bash install.sh
   ```

The installer saves the prior values before changing them. If an install step fails, it attempts to restore the saved values and reports whether rollback was incomplete.

## Restore

Run:

```sh
bash uninstall.sh
```

The uninstaller restores the saved settings and removes only this project's backup and wallpaper files. If you changed the affected GNOME settings after installation, restoring will replace those values with the values captured at install time.

## Optional frosted-glass panels

The repository includes a small `TailsBlurredPanels` GNOME Shell theme adapted from the MIT-licensed [gnome-panel-blur-theme](https://github.com/michielvha/gnome-panel-blur-theme) project. It adds frosted glass to calendar, notification, quick-settings, and popup menus. It does not add custom mouse cursors, icons, fonts, or Apple assets.

Requirements:

- GNOME's User Themes extension must be installed and recognized by Tails.
- Tails Persistent Storage must be available at `~/Persistent`.
- The theme is for GNOME Shell appearance only; test it on a non-sensitive session before relying on it.

Install and remove it separately:

```sh
bash install-blur.sh
bash uninstall-blur.sh
```

The blur installer saves the previous GNOME Shell theme in Persistent Storage and removes the copied theme during uninstall.

## Complete Gnomintosh-style suite

For the full look, `install-suite.sh` installs the packaged open-source WhiteSur GTK theme, WhiteSur icon theme, WhiteSur cursor theme, and the Gnomintosh GNOME `dconf` profile. It is user-level and does not call `sudo`.

```sh
bash install-suite.sh
bash uninstall-suite.sh
```

The suite expects:

- GNOME, Persistent Storage at `~/Persistent`, Dash to Dock, and enough free space in the user account
- A trusted copy of the packaged upstream repositories
- The optional Just Perfection settings to be ignored or applied only when that extension/schema is available

The suite intentionally does **not** include Gnomintosh's SF Pro font or official macOS wallpapers. It uses your existing fonts and the existing project wallpaper. Third-party components retain their upstream source and license files.

## Cursors and icons

The complete suite now packages and optionally enables GPL-3.0 WhiteSur cursors and icons.

License-compatible alternatives found during the review:

- [Bibata Cursor](https://github.com/ful1e5/Bibata_Cursor) - GPL-3.0, open-source cursor set
- [Yaru](https://github.com/ubuntu/yaru) - GPL-3.0, Ubuntu GNOME icon and cursor theme
- [WhiteSur cursors](https://github.com/vinceliuice/WhiteSur-cursors) - GPL-3.0, macOS-inspired cursor set

WhiteSur is still not copied as a full suite because it includes or expects additional icon/font/theme assets and may contain branding or media beyond the MIT/GPL project code. Cursor support should remain opt-in and should be installed only from a Tails-supported package source.

## Development checks

```sh
bash -n install.sh uninstall.sh
bash -n install-blur.sh uninstall-blur.sh
bash -n install-suite.sh uninstall-suite.sh
bash tests/test_scripts.sh
```

The test uses mocked GNOME commands; it does not replace testing on a supported Tails release.
