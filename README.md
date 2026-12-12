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

## Development checks

```sh
bash -n install.sh uninstall.sh
bash tests/test_scripts.sh
```

The test uses mocked GNOME commands; it does not replace testing on a supported Tails release.
