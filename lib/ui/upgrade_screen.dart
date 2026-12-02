import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/buy.dart';
import '../core/entitlement.dart';
import '../core/license.dart';
import '../l10n/strings.dart';
import '../state.dart';
import 'update_dialog.dart';

class UpgradeScreen extends StatefulWidget {
  const UpgradeScreen({super.key});

  @override
  State<UpgradeScreen> createState() => _UpgradeScreenState();
}

class _UpgradeScreenState extends State<UpgradeScreen> {
  final _key = TextEditingController();
  bool _busy = false;
  bool _checking = false;
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((p) {
      if (mounted) setState(() => _version = '${p.version} (${p.buildNumber})');
    });
  }

  Future<void> _checkUpdate() async {
    setState(() => _checking = true);
    final u = await app.checkForUpdateNow();
    if (!mounted) return;
    setState(() => _checking = false);
    if (u == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(L10n.t('upToDate'))));
    } else {
      await showUpdateDialog(context, u);
    }
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  TableRow _row(String feature, String free, String pro, {bool head = false}) {
    final st = TextStyle(fontWeight: head ? FontWeight.bold : FontWeight.normal);
    Widget c(String t, [TextAlign a = TextAlign.center]) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Text(t, style: st, textAlign: a),
        );
    return TableRow(children: [c(feature, TextAlign.start), c(free), c(pro)]);
  }

  Future<void> _activate() async {
    final text = _key.text.trim();
    if (text.isEmpty) return;
    setState(() => _busy = true);
    final r = await app.activateWithKey(text);
    if (!mounted) return;
    setState(() => _busy = false);
    final msg = switch (r.status) {
      LicenseStatus.ok => L10n.t('keyOk'),
      LicenseStatus.malformed => L10n.t('keyMalformed'),
      LicenseStatus.badSignature => L10n.t('keyBadSig'),
      LicenseStatus.expired =>
        '${L10n.t('keyExpired')} ${L10n.date(r.expiry!)}',
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    if (r.isValid) _key.clear();
  }

  Future<void> _buy() async {
    if (app.deviceId.isEmpty) return;
    final ok = await launchUrl(buyProUri(app.deviceId),
        mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.t('openBrowserFailed'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(L10n.t('upgrade'))),
      body: ListenableBuilder(
        listenable: app,
        builder: (ctx, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (app.isPro)
              Card(
                color: Theme.of(ctx).colorScheme.primaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.workspace_premium),
                  title: Text(
                      '${L10n.t('proActive')} ${L10n.date(app.proUntil!)}'),
                ),
              ),
            const SizedBox(height: 8),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(1.4),
                2: FlexColumnWidth(1.6),
              },
              border: TableBorder(
                  horizontalInside:
                      BorderSide(color: Theme.of(ctx).dividerColor)),
              children: [
                _row('', L10n.t('free'), L10n.t('pro'), head: true),
                _row(L10n.t('fCalc'), '✓', '✓'),
                _row(L10n.t('fHistory'), L10n.digits('$kFreeEstimateLimit'),
                    L10n.t('unlimited')),
                _row(L10n.t('fWatermark'), '✗', '✓'),
                _row(L10n.t('fCompany'), '✗', '✓'),
              ],
            ),
            const SizedBox(height: 24),
            Text(L10n.t('activateTitle'),
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(L10n.t('deviceId'),
                        style: Theme.of(ctx).textTheme.labelLarge),
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            app.deviceId.isEmpty ? '…' : app.deviceId,
                            style: Theme.of(ctx)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontFeatures: const [
                              FontFeature.tabularFigures()
                            ]),
                          ),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.copy, size: 18),
                          label: Text(L10n.t('copyId')),
                          onPressed: app.deviceId.isEmpty
                              ? null
                              : () async {
                                  await Clipboard.setData(
                                      ClipboardData(text: app.deviceId));
                                  if (!ctx.mounted) return;
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                          content: Text(L10n.t('copied'))));
                                },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(L10n.t('howToGetKey'),
                        style: Theme.of(ctx).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: const Color(0xFF188038)),
              icon: const Icon(Icons.shopping_cart_checkout),
              label: Text(L10n.t('buyPro')),
              onPressed: app.deviceId.isEmpty ? null : _buy,
            ),
            const SizedBox(height: 6),
            Text(L10n.t('buyProHint'),
                style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 20),
            Text(L10n.t('orEnterKey'),
                style: Theme.of(ctx).textTheme.titleSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _key,
              decoration: InputDecoration(
                labelText: L10n.t('licenseKey'),
                border: const OutlineInputBorder(),
                hintText: 'PCC1-…',
              ),
              maxLines: 3,
              minLines: 1,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.visiblePassword,
              onSubmitted: (_) => _activate(),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.workspace_premium),
              label: Text(L10n.t('activate')),
              onPressed: _busy ? null : _activate,
            ),
            const SizedBox(height: 28),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.system_update),
              title: Text('${L10n.t('version')} ${L10n.digits(_version)}'),
              trailing: _checking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : TextButton(
                      onPressed: _checkUpdate,
                      child: Text(L10n.t('checkUpdate'))),
            ),
            // Never shipped: only exists in debug builds for testing Pro features.
            if (kDebugMode && !app.isPro) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: app.activatePro1Year,
                child: Text(L10n.t('testActivate')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
