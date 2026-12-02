import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/company.dart';
import '../core/models.dart';
import '../core/rates.dart';

/// Local SQLite storage (works offline).
class AppDb {
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'costing.db');
    _db = await openDatabase(path, version: 1, onCreate: (d, v) async {
      await d.execute(
          'CREATE TABLE estimates(id INTEGER PRIMARY KEY AUTOINCREMENT, data TEXT NOT NULL)');
      await d.execute(
          'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    });
    return _db!;
  }

  Future<List<Estimate>> loadEstimates() async {
    final rows = await (await db).query('estimates', orderBy: 'id DESC');
    final out = <Estimate>[];
    for (final r in rows) {
      try {
        out.add(Estimate.fromJson(r['id'] as int,
            Map<String, dynamic>.from(jsonDecode(r['data'] as String) as Map)));
      } catch (_) {
        // skip corrupted row
      }
    }
    return out;
  }

  /// Inserts or updates; returns the saved estimate with its id.
  Future<Estimate> saveEstimate(Estimate e) async {
    final d = await db;
    final data = jsonEncode(e.toJson());
    if (e.id == null) {
      final id = await d.insert('estimates', {'data': data});
      return e.copyWith(id: id);
    }
    await d.update('estimates', {'data': data},
        where: 'id = ?', whereArgs: [e.id]);
    return e;
  }

  Future<void> deleteEstimate(int id) async =>
      (await db).delete('estimates', where: 'id = ?', whereArgs: [id]);

  Future<String?> _get(String key) async {
    final r = await (await db)
        .query('settings', where: 'key = ?', whereArgs: [key], limit: 1);
    return r.isEmpty ? null : r.first['value'] as String;
  }

  Future<void> _set(String key, String value) async => (await db).insert(
      'settings', {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace);

  Future<Rates> loadRates() async {
    final s = await _get('rates');
    if (s == null) return Rates.defaults();
    try {
      return Rates.fromJson(Map<String, dynamic>.from(jsonDecode(s) as Map));
    } catch (_) {
      return Rates.defaults();
    }
  }

  Future<void> saveRates(Rates r) => _set('rates', jsonEncode(r.toJson()));

  Future<DateTime?> loadProUntil() async {
    final s = await _get('proUntil');
    return s == null ? null : DateTime.tryParse(s);
  }

  Future<void> saveProUntil(DateTime d) => _set('proUntil', d.toIso8601String());

  Future<String?> loadLicenseKey() => _get('licenseKey');
  Future<void> saveLicenseKey(String k) => _set('licenseKey', k);

  Future<DateTime?> loadLastUpdateCheck() async {
    final v = await _get('lastUpdateCheck');
    return v == null ? null : DateTime.tryParse(v);
  }
  Future<void> saveLastUpdateCheck(DateTime d) =>
      _set('lastUpdateCheck', d.toIso8601String());

  Future<String?> loadInstallId() => _get('installId');
  Future<void> saveInstallId(String id) => _set('installId', id);

  Future<CompanyProfile> loadCompany() async {
    final s = await _get('company');
    if (s == null) return const CompanyProfile();
    try {
      return CompanyProfile.fromJson(
          Map<String, dynamic>.from(jsonDecode(s) as Map));
    } catch (_) {
      return const CompanyProfile();
    }
  }

  Future<void> saveCompany(CompanyProfile c) =>
      _set('company', jsonEncode(c.toJson()));

  Future<bool> loadBangla() async => (await _get('lang')) != 'en';
  Future<void> saveBangla(bool bn) => _set('lang', bn ? 'bn' : 'en');
}
