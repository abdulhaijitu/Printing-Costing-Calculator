import 'package:flutter/material.dart';

import '../core/entitlement.dart';
import '../l10n/strings.dart';
import '../state.dart';
import 'estimate_list.dart';
import 'estimate_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.asset('assets/logo.png', height: 90),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            icon: const Icon(Icons.add),
            label: Text(L10n.t('newEstimate')),
            onPressed: () => Navigator.push(ctx,
                MaterialPageRoute(builder: (_) => const EstimateScreen())),
          ),
          const SizedBox(height: 24),
          if (!app.isPro)
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: const Icon(Icons.folder_open, size: 18),
                label: Text(
                    '${L10n.t('savedCount')}: ${L10n.digits('${app.history.length}')}/${L10n.digits('$kFreeEstimateLimit')}'),
              ),
            ),
          const SizedBox(height: 8),
          Text(L10n.t('recent'), style: Theme.of(ctx).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: EstimateList(items: app.history.take(5).toList(), shrink: true),
          ),
        ],
      ),
    );
  }
}
