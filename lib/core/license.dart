/// Offline, device-bound license keys. Pure Dart (no Flutter), unit-testable.
///
/// A key is issued by the developer's tool (`tool/license.dart`) for one
/// Device ID and one expiry date, signed with an Ed25519 private key that
/// never leaves the developer's machine. The app only holds the public key,
/// so it can check a key but cannot mint one.
///
/// Key format:  `PCC1-<base64url, no padding>` where the payload is
/// `expiry (YYYYMMDD as 8 ASCII bytes) + signature (64 bytes)`.
/// Signed message: `pcc-v1|<DEVICE-ID>|<YYYYMMDD>`.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

const String kLicensePrefix = 'PCC1-';

/// Turns a raw platform identifier into the short ID shown to the customer,
/// e.g. `7K3F-Q9ZA`. Stable for the same input.
Future<String> deviceIdFromRaw(String raw) async {
  final h = await Sha256().hash(utf8.encode('pcc-device|$raw'));
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I
  final b = StringBuffer();
  for (var i = 0; i < 8; i++) {
    b.write(alphabet[h.bytes[i] % alphabet.length]);
    if (i == 3) b.write('-');
  }
  return b.toString();
}

/// Normalises what the customer typed: trims, uppercases, drops spaces.
String normaliseDeviceId(String s) =>
    s.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');

String _yyyymmdd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}'
    '${d.month.toString().padLeft(2, '0')}'
    '${d.day.toString().padLeft(2, '0')}';

DateTime? _parseYyyymmdd(String s) {
  if (s.length != 8) return null;
  final y = int.tryParse(s.substring(0, 4));
  final m = int.tryParse(s.substring(4, 6));
  final d = int.tryParse(s.substring(6, 8));
  if (y == null || m == null || d == null) return null;
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  // Expiry is the end of that day.
  return DateTime(y, m, d, 23, 59, 59);
}

List<int> _message(String deviceId, String yyyymmdd) =>
    utf8.encode('pcc-v1|$deviceId|$yyyymmdd');

/// Issues a key. Used by the developer tool and by tests, never by the app.
Future<String> issueLicenseKey({
  required SimpleKeyPair keyPair,
  required String deviceId,
  required DateTime expiry,
}) async {
  final id = normaliseDeviceId(deviceId);
  final exp = _yyyymmdd(expiry);
  final sig = await Ed25519().sign(_message(id, exp), keyPair: keyPair);
  final payload = Uint8List.fromList([...ascii.encode(exp), ...sig.bytes]);
  return kLicensePrefix + base64Url.encode(payload).replaceAll('=', '');
}

enum LicenseStatus { ok, malformed, badSignature, expired }

class LicenseCheck {
  final LicenseStatus status;
  final DateTime? expiry;
  const LicenseCheck(this.status, [this.expiry]);
  bool get isValid => status == LicenseStatus.ok;
}

/// Verifies [key] for [deviceId] against [publicKeyBytes] (32 bytes).
Future<LicenseCheck> verifyLicenseKey({
  required String key,
  required String deviceId,
  required List<int> publicKeyBytes,
  DateTime? now,
}) async {
  final k = key.trim().replaceAll(RegExp(r'\s+'), '');
  if (!k.toUpperCase().startsWith(kLicensePrefix)) {
    return const LicenseCheck(LicenseStatus.malformed);
  }
  Uint8List payload;
  try {
    var b64 = k.substring(kLicensePrefix.length);
    b64 = b64.padRight(b64.length + (4 - b64.length % 4) % 4, '=');
    payload = base64Url.decode(b64);
  } catch (_) {
    return const LicenseCheck(LicenseStatus.malformed);
  }
  if (payload.length != 8 + 64) {
    return const LicenseCheck(LicenseStatus.malformed);
  }
  final exp = ascii.decode(payload.sublist(0, 8), allowInvalid: true);
  final expiry = _parseYyyymmdd(exp);
  if (expiry == null) return const LicenseCheck(LicenseStatus.malformed);

  final sig = Signature(payload.sublist(8),
      publicKey: SimplePublicKey(publicKeyBytes, type: KeyPairType.ed25519));
  final ok = await Ed25519()
      .verify(_message(normaliseDeviceId(deviceId), exp), signature: sig);
  if (!ok) return LicenseCheck(LicenseStatus.badSignature, expiry);

  if ((now ?? DateTime.now()).isAfter(expiry)) {
    return LicenseCheck(LicenseStatus.expired, expiry);
  }
  return LicenseCheck(LicenseStatus.ok, expiry);
}
