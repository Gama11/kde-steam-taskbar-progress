# kde-steam-taskbar-progress

Shows Steam's download progress on its icon in the KDE Plasma task manager.

Written for CachyOS / Arch with Plasma 6. It looks for both the native and the
Flatpak version of Steam, and includes library folders on other drives.

## Install

Run as your normal user, not with `sudo`:

```bash
./install.sh
```

This installs `python-gobject` if it's missing, copies the script to
`~/.local/bin`, and sets up a systemd user service that starts at login. Run it
again to update.

To remove it:

```bash
./install.sh --uninstall
```

## Usage

The service needs no configuration. To see what it detects, run the script in a
terminal:

```bash
./kde-steam-taskbar-progress -v
```

| Option | Meaning |
|---|---|
| `-v`, `--verbose` | Print progress on every check |
| `--interval SEC` | Seconds between checks (default: 2) |
| `--stale SEC` | Hide the bar if nothing was written to the download folder for this long (default: 60) |

Service status and log:

```bash
systemctl --user status kde-steam-taskbar-progress
journalctl --user -u kde-steam-taskbar-progress
```

## How it works

- **Progress** is the size of `steamapps/downloading/<appid>` compared with the
  expected size in the game's `appmanifest_<appid>.acf`. Steam rarely updates the
  manifest's own progress counters during a download.
- **Pauses** are read from Steam's `logs/content_log.txt`. The bar is hidden while a
  download is paused.
- **The bar** is set with the `com.canonical.Unity.LauncherEntry` D-Bus signal.

## Limitations

- The percentage can differ from Steam's, because it measures data on disk
  instead of bytes downloaded.
- With several downloads, only the one written to most recently is shown.
- Steam's file and log formats are undocumented and may change.

## License

[MIT](LICENSE)
