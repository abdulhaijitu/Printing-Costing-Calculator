import 'dart:io';
import 'dart:math';

import 'package:android_id/android_id.dart';

import '../core/license.dart';
import 'db.dart';

/// The short Device ID shown on the Upgrade screen and bound into license keys.
///
/// Android: derived from ANDROID_ID (stable per device + app signing key until
/// a factory reset). Elsewhere: a random install id persisted in the local DB.
Future<String> loadDeviceId(AppDb db) async {
  String? raw;
  if (Platform.isAndroid) {
    try {
      raw = await const AndroidId().getId();
    } catch (_) {
      raw = null;
    }
  }
  if (raw == null || raw.isEmpty) {
    raw = await db.loadInstallId();
    if (raw == null) {
      final r = Random.secure();
      raw = List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
      await db.saveInstallId(raw);
    }
  }
  return deviceIdFromRaw(raw);
}
