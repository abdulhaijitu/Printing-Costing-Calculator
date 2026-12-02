import 'package:flutter/foundation.dart';

import 'core/company.dart';
import 'core/entitlement.dart';
import 'core/license.dart';
import 'core/license_public_key.dart';
import 'core/models.dart';
import 'core/rates.dart';
import 'core/update.dart';
import 'data/db.dart';
import 'data/device_id.dart';
import 'data/updater.dart';
import 'l10n/strings.dart';

class FreeLimitReached implements Exception {}

class AppState extends ChangeNotifier {
  final AppDb _db = AppDb();
  Rates rates = Rates.defaults();
  List<Estimate> history = [];
  DateTime? proUntil;
  CompanyProfile company = const CompanyProfile();

  /// Short ID the customer sends you to get a license key (e.g. 7K3F-Q9ZA).
  String deviceId = '';

  bool get isPro => isProActive(proUntil, DateTime.now());
  bool get canSaveNew =>
      canSaveNewEstimate(savedCount: history.length, isPro: isPro);

  Future<void> init() async {
    L10n.bn = await _db.loadBangla();
    rates = await _db.loadRates();
    history = await _db.loadEstimates();
    proUntil = await _db.loadProUntil();
    company = await _db.loadCompany();
    deviceId = await loadDeviceId(_db);
    notifyListeners();
  }

  /// Checks a license key the customer typed; on success unlocks Pro until
  /// the key's expiry and remembers the key.
  Future<LicenseCheck> activateWithKey(String key) async {
    final r = await verifyLicenseKey(
        key: key, deviceId: deviceId, publicKeyBytes: kLicensePublicKey);
    if (r.isValid) {
      proUntil = r.expiry;
      notifyListeners();
      await _db.saveProUntil(proUntil!);
      await _db.saveLicenseKey(key.trim());
    }
    return r;
  }

  /// Automatic check, at most once per [kUpdateCheckInterval]. Returns the
  /// update to offer, or null (not due, offline, or already latest).
  Future<UpdateInfo?> maybeCheckForUpdate() async {
    final now = DateTime.now();
    if (!updateCheckDue(await _db.loadLastUpdateCheck(), now)) return null;
    final u = await fetchAvailableUpdate();
    await _db.saveLastUpdateCheck(now);
    return u;
  }

  /// Manual check from the Upgrade screen; always contacts the server.
  Future<UpdateInfo?> checkForUpdateNow() async {
    final u = await fetchAvailableUpdate();
    await _db.saveLastUpdateCheck(DateTime.now());
    return u;
  }

  Future<void> setBangla(bool bn) async {
    L10n.bn = bn;
    notifyListeners();
    await _db.saveBangla(bn);
  }

  Future<void> saveRates(Rates r) async {
    rates = r;
    notifyListeners();
    await _db.saveRates(r);
  }

  /// New estimates are limited on Free; edits are always allowed.
  Future<Estimate> saveEstimate(Estimate e) async {
    if (e.id == null && !canSaveNew) throw FreeLimitReached();
    final saved = await _db.saveEstimate(e);
    history = await _db.loadEstimates();
    notifyListeners();
    return saved;
  }

  Future<void> deleteEstimate(int id) async {
    await _db.deleteEstimate(id);
    history = await _db.loadEstimates();
    notifyListeners();
  }

  Future<void> saveCompany(CompanyProfile c) async {
    company = c;
    notifyListeners();
    await _db.saveCompany(c);
  }

  /// Called by the billing layer once a purchase is verified.
  /// Until Google Play Billing is connected, only a debug build calls this.
  Future<void> activatePro1Year() async {
    proUntil = proExpiryFrom(DateTime.now());
    notifyListeners();
    await _db.saveProUntil(proUntil!);
  }
}

final AppState app = AppState();
