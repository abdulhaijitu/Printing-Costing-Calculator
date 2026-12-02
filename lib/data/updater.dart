import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../core/update.dart';

/// Fetches version.json and returns the update if it is newer than the
/// installed build, else null. Never throws: a failed check is just "none".
Future<UpdateInfo?> fetchAvailableUpdate() async {
  try {
    final info = await PackageInfo.fromPlatform();
    final installed = int.tryParse(info.buildNumber) ?? 0;
    final r = await http
        .get(Uri.parse(kUpdateManifestUrl), headers: {'Cache-Control': 'no-cache'})
        .timeout(const Duration(seconds: 12));
    if (r.statusCode != 200) return null;
    final u = UpdateInfo.parse(r.body);
    return u.isNewerThan(installed) ? u : null;
  } catch (_) {
    return null;
  }
}

class UpdateDownloadError implements Exception {
  final String reason; // 'network' | 'checksum'
  UpdateDownloadError(this.reason);
}

/// Downloads the APK to the app's cache, verifies its SHA-256, and returns
/// the file. [onProgress] gets 0..1 (or -1 when the size is unknown).
Future<File> downloadUpdate(UpdateInfo u,
    {void Function(double)? onProgress}) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/update-${u.versionCode}.apk');

  // Reuse an already-verified download (e.g. user tapped "later" earlier).
  if (await file.exists() && await _sha256(file) == u.sha256) return file;

  final client = http.Client();
  try {
    final req = http.Request('GET', u.apk);
    final resp = await client.send(req).timeout(const Duration(seconds: 30));
    if (resp.statusCode != 200) throw UpdateDownloadError('network');
    final total = resp.contentLength ?? u.size;
    var got = 0;
    final sink = file.openWrite();
    try {
      await for (final chunk in resp.stream) {
        sink.add(chunk);
        got += chunk.length;
        onProgress?.call(total > 0 ? got / total : -1);
      }
    } finally {
      await sink.close();
    }
  } on UpdateDownloadError {
    rethrow;
  } catch (_) {
    throw UpdateDownloadError('network');
  } finally {
    client.close();
  }

  if (await _sha256(file) != u.sha256) {
    try {
      await file.delete();
    } catch (_) {}
    throw UpdateDownloadError('checksum');
  }
  return file;
}

Future<String> _sha256(File f) async =>
    (await sha256.bind(f.openRead()).first).toString();

/// Hands the APK to Android's package installer. The user still taps
/// "Install" there; a sideloaded app cannot install silently.
Future<bool> launchInstaller(File apk) async {
  final r = await OpenFilex.open(apk.path,
      type: 'application/vnd.android.package-archive');
  return r.type == ResultType.done;
}
