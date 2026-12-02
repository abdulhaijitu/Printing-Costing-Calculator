import 'package:flutter/material.dart';

import '../core/calculator.dart';
import '../core/models.dart';
import '../l10n/strings.dart';
import '../state.dart';
import 'result_screen.dart';

/// Shared list used by Home (recent) and History (all).
class EstimateList extends StatelessWidget {
  final List<Estimate> items;
  final bool shrink;
  const EstimateList({super.key, required this.items, this.shrink = false});

  Future<bool> _confirm(BuildContext c) async =>
      await showDialog<bool>(
        context: c,
        builder: (ctx) => AlertDialog(
          title: Text(L10n.t('deleteQ')),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(L10n.t('cancel'))),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(L10n.t('delete'))),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(child: Text(L10n.t('empty'))),
      );
    }
    return ListView.separated(
      shrinkWrap: shrink,
      physics: shrink ? const NeverScrollableScrollPhysics() : null,
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (ctx, i) {
        final e = items[i];
        final s = summarize(e.lines, e.profitPercent, e.quantity);
        return ListTile(
          title: Text(e.customer),
          subtitle: Text('${e.job} • ${L10n.date(e.createdAt)}'),
          trailing: Text(L10n.money(s.price),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          onTap: () => Navigator.push(
              ctx, MaterialPageRoute(builder: (_) => ResultScreen(estimate: e))),
          onLongPress: () async {
            if (e.id != null && await _confirm(ctx)) {
              await app.deleteEstimate(e.id!);
            }
          },
        );
      },
    );
  }
}
