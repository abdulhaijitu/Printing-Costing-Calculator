import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:printing_costing_calculator/core/license.dart';

void main() {
  late SimpleKeyPair kp;
  late List<int> pub;
  final now = DateTime(2026, 12, 2);

  setUpAll(() async {
    kp = await Ed25519().newKeyPair();
    pub = (await kp.extractPublicKey()).bytes;
  });

  test('device id is short, stable and has no ambiguous chars', () async {
    final a = await deviceIdFromRaw('abc123');
    final b = await deviceIdFromRaw('abc123');
    expect(a, b);
    expect(a, matches(RegExp(r'^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$')));
    expect(await deviceIdFromRaw('other'), isNot(a));
  });

  test('valid key for the right device unlocks until expiry', () async {
    final key = await issueLicenseKey(
        keyPair: kp, deviceId: 'ABCD-EFGH', expiry: DateTime(2027, 12, 2));
    expect(key, startsWith(kLicensePrefix));
    final r = await verifyLicenseKey(
        key: key, deviceId: 'abcd-efgh ', publicKeyBytes: pub, now: now);
    expect(r.status, LicenseStatus.ok);
    expect(r.expiry, DateTime(2027, 12, 2, 23, 59, 59));
  });

  test('same key on another device is rejected', () async {
    final key = await issueLicenseKey(
        keyPair: kp, deviceId: 'ABCD-EFGH', expiry: DateTime(2027, 12, 2));
    final r = await verifyLicenseKey(
        key: key, deviceId: 'ZZZZ-9999', publicKeyBytes: pub, now: now);
    expect(r.status, LicenseStatus.badSignature);
  });

  test('expired key is rejected but reports its expiry', () async {
    final key = await issueLicenseKey(
        keyPair: kp, deviceId: 'ABCD-EFGH', expiry: DateTime(2026, 1, 1));
    final r = await verifyLicenseKey(
        key: key, deviceId: 'ABCD-EFGH', publicKeyBytes: pub, now: now);
    expect(r.status, LicenseStatus.expired);
    expect(r.expiry, DateTime(2026, 1, 1, 23, 59, 59));
  });

  test('key is valid through the whole expiry day', () async {
    final key = await issueLicenseKey(
        keyPair: kp, deviceId: 'ABCD-EFGH', expiry: DateTime(2026, 12, 2));
    final r = await verifyLicenseKey(
        key: key,
        deviceId: 'ABCD-EFGH',
        publicKeyBytes: pub,
        now: DateTime(2026, 12, 2, 20));
    expect(r.status, LicenseStatus.ok);
  });

  test('key signed by a different private key is rejected', () async {
    final other = await Ed25519().newKeyPair();
    final key = await issueLicenseKey(
        keyPair: other, deviceId: 'ABCD-EFGH', expiry: DateTime(2027, 1, 1));
    final r = await verifyLicenseKey(
        key: key, deviceId: 'ABCD-EFGH', publicKeyBytes: pub, now: now);
    expect(r.status, LicenseStatus.badSignature);
  });

  test('tampered expiry inside the key is rejected', () async {
    final key = await issueLicenseKey(
        keyPair: kp, deviceId: 'ABCD-EFGH', expiry: DateTime(2026, 1, 1));
    // Re-encode with a later date but the old signature.
    final later = await issueLicenseKey(
        keyPair: kp, deviceId: 'ABCD-EFGH', expiry: DateTime(2030, 1, 1));
    final forged = later.substring(0, kLicensePrefix.length + 11) +
        key.substring(kLicensePrefix.length + 11);
    final r = await verifyLicenseKey(
        key: forged, deviceId: 'ABCD-EFGH', publicKeyBytes: pub, now: now);
    expect(r.status, isNot(LicenseStatus.ok));
  });

  test('garbage input is malformed, not a crash', () async {
    for (final junk in ['', 'hello', 'PCC1-', 'PCC1-!!!', 'PCC1-QUJD']) {
      final r = await verifyLicenseKey(
          key: junk, deviceId: 'ABCD-EFGH', publicKeyBytes: pub, now: now);
      expect(r.status, LicenseStatus.malformed, reason: junk);
    }
  });
}
