import 'dart:io';

import 'package:droidkit/src/version.dart';
import 'package:test/test.dart';

void main() {
  test('packageVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(packageVersion, version);
  });

  test('CHANGELOG has an entry for the current version', () {
    final changelog = File('CHANGELOG.md').readAsStringSync();
    expect(changelog, contains('## $packageVersion'));
  });

  group('isStandaloneBinary', () {
    test('is false under the Dart VM', () {
      expect(isStandaloneBinary('/usr/lib/dart/bin/dart'), isFalse);
      expect(isStandaloneBinary(r'C:\dart-sdk\bin\dart.exe'), isFalse);
      expect(isStandaloneBinary('/sdk/bin/dartaotruntime'), isFalse);
    });

    test('is true for a compiled droidkit binary', () {
      expect(isStandaloneBinary('/home/me/.droidkit/bin/droidkit'), isTrue);
      expect(isStandaloneBinary(r'C:\droidkit\droidkit.exe'), isTrue);
    });
  });

  test('hints match the install method', () {
    expect(updateHint(standalone: false), contains('dart pub global'));
    expect(updateHint(standalone: true), contains('install'));
    expect(
      uninstallHint(standalone: true, executable: '/opt/droidkit'),
      'delete /opt/droidkit',
    );
    expect(uninstallHint(standalone: false), contains('deactivate'));
  });
}
