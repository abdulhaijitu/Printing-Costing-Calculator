import 'package:flutter_test/flutter_test.dart';
import 'package:printing_costing_calculator/core/update.dart';

const _ok = '''
{"versionCode":5,"version":"1.3.0",
 "apk":"https://github.com/x/y/releases/download/v1.3.0/a.apk",
 "sha256":"4AFBA41EE3A4077B217EF9E87C2850937C45AFB49D55311F39B066EFD64B3C7D",
 "size":57000000,"notes_bn":"নতুন","notes_en":"new"}''';

void main() {
  test('parses version.json and compares build numbers', () {
    final u = UpdateInfo.parse(_ok);
    expect(u.versionCode, 5);
    expect(u.version, '1.3.0');
    expect(u.sha256, startsWith('4afba41e')); // normalised to lower case
    expect(u.isNewerThan(4), isTrue);
    expect(u.isNewerThan(5), isFalse);
    expect(u.isNewerThan(6), isFalse);
  });

  test('rejects unusable manifests', () {
    expect(() => UpdateInfo.parse('[]'), throwsFormatException);
    expect(() => UpdateInfo.parse('{"versionCode":"5"}'), throwsFormatException);
    expect(() => UpdateInfo.parse(_ok.replaceFirst('https://', 'http://')),
        throwsFormatException);
    expect(() => UpdateInfo.parse(_ok.replaceFirst('4AFBA41E', 'ZZZZZZZZ')),
        throwsFormatException);
  });

  test('automatic check is rate limited', () {
    final now = DateTime(2026, 12, 3, 10);
    expect(updateCheckDue(null, now), isTrue);
    expect(updateCheckDue(now.subtract(const Duration(hours: 2)), now), isFalse);
    expect(updateCheckDue(now.subtract(const Duration(hours: 21)), now), isTrue);
  });
}
