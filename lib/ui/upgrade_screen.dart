import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/entitlement.dart';
import '../l10n/strings.dart';
import '../state.dart';

class UpgradeScreen extends StatelessWidget {
  const UpgradeScreen({super.key});

  TableRow _row(String feature, String free, String pro, {bool head = false}) {
    final st = TextStyle(fontWeight: head ? FontWeight.bold : FontWeight.normal);
    Widget c(String t, [TextAlign a = TextAlign.center]) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Text(t, style: st, textAlign: a),
        );
    return TableRow(children: [c(feature, TextAlign.start), c(free), c(pro)]);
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
            if (!app.isPro)
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                icon: const Icon(Icons.workspace_premium),
                label: Text(L10n.t('subscribe')),
                onPressed: () => ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(L10n.t('billingSoon')))),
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
