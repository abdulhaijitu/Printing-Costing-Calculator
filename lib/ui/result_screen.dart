import 'package:flutter/material.dart';

import '../core/calculator.dart';
import '../core/models.dart';
import '../l10n/strings.dart';
import '../pdf/quote_pdf.dart';
import '../state.dart';
import 'estimate_screen.dart';

class ResultScreen extends StatefulWidget {
  final Estimate estimate;
  const ResultScreen({super.key, required this.estimate});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final ok = await shareQuotePdf(widget.estimate,
          isPro: app.isPro, company: app.company);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(L10n.t('pdfFontNote'))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.estimate;
    final s = summarize(e.lines, e.profitPercent, e.quantity);
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(L10n.t('quote')), actions: [
        IconButton(
          tooltip: L10n.t('edit'),
          icon: const Icon(Icons.edit),
          onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (_) => EstimateScreen(existing: e))),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(e.customer, style: tt.headlineSmall),
          Text(e.job, style: tt.titleMedium),
          Text(
              '${e.quantity > 0 ? '${L10n.num(e.quantity.toDouble(), maxDecimals: 0)} • ' : ''}${L10n.date(e.createdAt)}'),
          const SizedBox(height: 16),
          Card(
            child: Column(children: [
              for (var i = 0; i < e.lines.length; i++)
                ListTile(
                  dense: true,
                  leading: Text(L10n.digits('${i + 1}')),
                  title: Text(L10n.section(e.lines[i].section)),
                  subtitle:
                      e.lines[i].note.isEmpty ? null : Text(e.lines[i].note),
                  trailing: Text(L10n.num(e.lines[i].amount)),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _row(L10n.t('totalCost'), L10n.money(s.total)),
                _row('${L10n.t('profitAmt')} (${L10n.num(e.profitPercent)}%)',
                    L10n.money(s.profit)),
                const Divider(),
                _row(L10n.t('custPrice'), L10n.money(s.price), big: true),
                if (s.perUnit != null)
                  _row(L10n.t('perUnit'), L10n.perUnit(s.perUnit!)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: _busy ? null : _share,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.picture_as_pdf),
            label: Text(L10n.t('sharePdf')),
          ),
        ],
      ),
    );
  }

  Widget _row(String a, String b, {bool big = false}) {
    final st = TextStyle(
        fontWeight: big ? FontWeight.bold : FontWeight.normal,
        fontSize: big ? 20 : 15);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(a, style: st), Text(b, style: st)],
      ),
    );
  }
}
