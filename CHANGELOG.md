## 1.0.2

- Standalone binaries (Linux, macOS, Windows) on every GitHub release, with
  `install.sh` / `install.ps1` installers. No Dart needed.
- Update and uninstall hints now match how droidkit was installed.
- Only suggest an update when pub.dev has a newer version.
- Fix: emulators created when `$HOME` differs from the account home
  (containers, CI) landed where `list` and `doctor` could not see them.

## 1.0.1

- `avd create` now takes the device as a positional arg.
- Validate the device profile before downloading the system image.

## 1.0.0

Initial release: install and manage the Android SDK, JDK and emulators for
Flutter without Android Studio.
