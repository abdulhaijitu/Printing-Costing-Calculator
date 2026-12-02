import 'dart:convert';

/// Where the app looks for a newer version. The file is tiny JSON:
/// {"versionCode":5,"version":"1.3.0","apk":"https://…/x.apk",
///  "sha256":"…","size":57000000,"notes_bn":"…","notes_en":"…"}
const String kUpdateManifestUrl = 'https://pcc.ctweb.app/version.json';

/// How often the app checks on its own (manual checks are always allowed).
const Duration kUpdateCheckInterval = Duration(hours: 20);

class UpdateInfo {
  final int versionCode;
  final String version;
  final Uri apk;
  final String sha256;
  final int size;
  final String notesBn;
  final String notesEn;

  const UpdateInfo({
    required this.versionCode,
    required this.version,
    required this.apk,
    required this.sha256,
    required this.size,
    required this.notesBn,
    required this.notesEn,
  });

  /// Parses version.json. Throws [FormatException] on anything unusable.
  factory UpdateInfo.parse(String json) {
    final m = jsonDecode(json);
    if (m is! Map) throw const FormatException('not an object');
    final code = m['versionCode'];
    final apk = Uri.tryParse((m['apk'] ?? '').toString());
    final sha = (m['sha256'] ?? '').toString().toLowerCase();
    if (code is! int || code <= 0) throw const FormatException('versionCode');
    if (apk == null || apk.scheme != 'https') throw const FormatException('apk');
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(sha)) {
      throw const FormatException('sha256');
    }
    return UpdateInfo(
      versionCode: code,
      version: (m['version'] ?? '').toString(),
      apk: apk,
      sha256: sha,
      size: (m['size'] is int) ? m['size'] as int : 0,
      notesBn: (m['notes_bn'] ?? '').toString(),
      notesEn: (m['notes_en'] ?? '').toString(),
    );
  }

  bool isNewerThan(int installedVersionCode) =>
      versionCode > installedVersionCode;
}

/// True when the app should contact the server again on its own.
bool updateCheckDue(DateTime? lastCheck, DateTime now) =>
    lastCheck == null || now.difference(lastCheck) >= kUpdateCheckInterval;
