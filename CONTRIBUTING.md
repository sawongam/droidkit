# Contributing to droidkit

Thanks for helping out! Bug reports, docs fixes and pull requests are all welcome.

## Reporting bugs

Open an [issue](https://github.com/sawongam/droidkit/issues/new/choose) and
include the output of `droidkit --verbose doctor`. Most Android toolchain
problems depend on the OS, CPU and what's already installed, so that output
saves a lot of back-and-forth.

## Development

You need the Dart SDK (3.12 or newer, bundled with Flutter).

```sh
git clone https://github.com/sawongam/droidkit
cd droidkit
dart pub get
dart run bin/droidkit.dart doctor     # run your local copy
dart pub global activate --source path .   # or install it as `droidkit`
```

Use `--sdk-root` and `DROIDKIT_HOME` to try changes without touching your
real setup:

```sh
DROIDKIT_HOME=/tmp/dk dart run bin/droidkit.dart --sdk-root /tmp/sdk setup --no-emulator
```

### Layout

| Path | What's there |
| --- | --- |
| `bin/droidkit.dart` | Entry point |
| `lib/src/commands/` | One file per CLI command |
| `lib/src/catalog/` | Parses Google's SDK repository XML and picks packages |
| `lib/src/sdk/`, `java/`, `avd/`, `tools/` | SDK, JDK, emulator and tool wrappers |
| `lib/src/net/`, `archive/` | Verified downloads and safe extraction |
| `test/` | Unit tests; `test/fixtures/` holds real catalog snapshots |

## Pull requests

1. Fork, then branch from `master`.
2. Keep the change focused, and add tests for new behavior.
3. Before pushing:

   ```sh
   dart format . && dart analyze --fatal-infos && dart test
   ```

4. Add a line to `CHANGELOG.md` if users will notice the change.
5. Use short [conventional commit](https://www.conventionalcommits.org/)
   messages, e.g. `fix: crash on empty catalog`.

CI runs the tests on Linux, macOS and Windows, installs a real SDK, boots an
emulator and builds a Flutter app, so it'll catch platform surprises.

## Releasing (maintainers)

1. Bump `version` in `pubspec.yaml` and `lib/src/version.dart`, and add the
   `CHANGELOG.md` entry.
2. Merge, then tag: `git tag v1.2.3 && git push origin v1.2.3`.
3. The Release workflow builds the binaries and publishes the GitHub Release.
4. Publish to pub.dev with `dart pub publish`.

By contributing you agree your work is released under the [MIT license](LICENSE).
