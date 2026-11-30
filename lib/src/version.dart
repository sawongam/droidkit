import 'dart:io';

import 'package:path/path.dart' as p;

/// The current droidkit version. Kept in sync with `pubspec.yaml` by a test.
const packageVersion = '1.0.1';

/// Whether droidkit runs as a standalone binary (from a GitHub release)
/// rather than through `dart pub global activate`.
///
/// [executable] defaults to [Platform.resolvedExecutable].
bool isStandaloneBinary([String? executable]) {
  final path = (executable ?? Platform.resolvedExecutable).replaceAll(
    r'\',
    '/',
  );
  final name = p.posix.basenameWithoutExtension(path).toLowerCase();
  return name != 'dart' && name != 'dartaotruntime';
}

/// How to update droidkit, for the way it was installed.
String updateHint({bool? standalone}) => (standalone ?? isStandaloneBinary())
    ? 'Re-run the install script from '
          'https://github.com/sawongam/droidkit#install'
    : 'dart pub global activate droidkit';

/// How to uninstall droidkit itself, for the way it was installed.
String uninstallHint({bool? standalone, String? executable}) =>
    (standalone ?? isStandaloneBinary(executable))
    ? 'delete ${executable ?? Platform.resolvedExecutable}'
    : 'dart pub global deactivate droidkit';
