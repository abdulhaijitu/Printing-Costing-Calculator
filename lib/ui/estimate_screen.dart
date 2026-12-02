import 'package:flutter/material.dart';

import '../core/calculator.dart';
import '../core/models.dart';
import '../l10n/strings.dart';
import '../state.dart';
import 'line_sheet.dart';
import 'result_screen.dart';
import 'upgrade_screen.dart';

class EstimateScreen extends StatefulWidget {
  final Estimate? existing;
  const EstimateScreen({super.key, this.existing});

  @override
  State<EstimateScreen> createState() => _EstimateScreenState();
}

class _EstimateScreenState extends State<EstimateScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _customer;
  late final TextEditingController _job;
  late final TextEditingController _qty;
  late final TextEditingController _profit;
  late List<CostLine> _lines;
  bool _profitFixed = false;
  String? _linesError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _customer = TextEditingController(text: e?.customer ?? '');
    _job = TextEditingController(text: e?.job ?? '');
    _qty = TextEditingController(text: e == null ? '' : '${e.quantity}');
    _profit = TextEditingController(
        text: e == null ? '20' : L10n.plain(e.profitPercent));
    _profitFixed = e?.profitFixed ?? false;
    _lines = List.of(e?.lines ?? []);
    for (final c in [_qty, _profit]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_customer, _job, _qty, _profit]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _quantity => (parseNum(_qty.text) ?? 0).floor();
  double get _profitPct => parseNum(_profit.text) ?? 0;

  Future<void> _addOrEdit([int? index]) async {
    final r = await showLineSheet(context,
        quantity: _quantity, existing: index == null ? null : _lines[index]);
    if (r == null) return;
    setState(() {
      _linesError = null;
      if (index == null) {
        _lines.add(r);
      } else {
        _lines[index] = r;
      }
    });
  }

  String? _numValidator(String? v, {bool allowEmpty = false}) {
    if (v == null || v.trim().isEmpty) {
      return allowEmpty ? null : L10n.t('required');
    }
    return parseNum(v) == null ? L10n.t('invalid') : null;
  }

  Future<void> _submit() async {
    final okForm = _form.currentState!.validate();
    if (_lines.isEmpty) {
      setState(() => _linesError = L10n.t('needItems'));
      return;
    }
    if (!okForm) return;
    final base = widget.existing;
    if (base == null && !app.canSaveNew) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(L10n.t('limitTitle')),
          content: Text(L10n.t('limitMsg')),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(L10n.t('cancel'))),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(L10n.t('upgrade'))),
          ],
        ),
      );
      if (go == true && mounted) {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const UpgradeScreen()));
      }
      return;
    }
    final est = Estimate(
      id: base?.id,
      customer: _customer.text.trim(),
      job: _job.text.trim(),
      quantity: _quantity,
      lines: _lines,
      profitPercent: _profitPct,
      profitFixed: _profitFixed,
      createdAt: base?.createdAt ?? DateTime.now(),
    );
    final saved = await app.saveEstimate(est);
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => ResultScreen(estimate: saved)));
  }

  @override
  Widget build(BuildContext context) {
    final s = summarize(_lines, _profitPct, _quantity, fixed: _profitFixed);
    return Scaffold(
      appBar: AppBar(
          title: Text(L10n.t(
              widget.existing == null ? 'newEstimate' : 'editEstimate'))),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _customer,
              decoration: InputDecoration(labelText: L10n.t('customer')),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? L10n.t('required') : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _job,
              decoration: InputDecoration(labelText: L10n.t('job')),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? L10n.t('required') : null,
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _qty,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: L10n.t('quantity')),
                  validator: (v) => _numValidator(v, allowEmpty: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _profit,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                      labelText: L10n.t('profit'),
                      suffixText: _profitFixed ? '৳' : '%'),
                  validator: _numValidator,
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: SegmentedButton<bool>(
                style: const ButtonStyle(
                    visualDensity: VisualDensity.compact),
                segments: [
                  ButtonSegment(
                      value: false, label: Text(L10n.t('profitPct'))),
                  ButtonSegment(
                      value: true, label: Text(L10n.t('profitFixedAmt'))),
                ],
                selected: {_profitFixed},
                onSelectionChanged: (v) =>
                    setState(() => _profitFixed = v.first),
              ),
            ),
            const SizedBox(height: 20),
            Text(L10n.t('section'), style: Theme.of(context).textTheme.titleMedium),
            if (_lines.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(L10n.t('noItems')),
              ),
            for (var i = 0; i < _lines.length; i++)
              Dismissible(
                key: ObjectKey(_lines[i]),
                direction: DismissDirection.endToStart,
                background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white)),
                onDismissed: (_) => setState(() => _lines.removeAt(i)),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(L10n.section(_lines[i].section)),
                  subtitle: _lines[i].note.isEmpty ? null : Text(_lines[i].note),
                  trailing: Text(L10n.money(_lines[i].amount)),
                  onTap: () => _addOrEdit(i),
                ),
              ),
            if (_linesError != null)
              Text(_linesError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            OutlinedButton.icon(
              onPressed: _addOrEdit,
              icon: const Icon(Icons.add),
              label: Text(L10n.t('addItem')),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(children: [
                  _row(L10n.t('totalCost'), L10n.money(s.total)),
                  _row(
                      '${L10n.t('profitAmt')} (${_profitFixed ? L10n.t('fixed') : '${L10n.num(_profitPct)}%'})',
                      L10n.money(s.profit)),
                  _row(L10n.t('custPrice'), L10n.money(s.price), bold: true),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _submit,
              child: Text(L10n.t('viewQuote')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String a, String b, {bool bold = false}) {
    final st = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(a, style: st), Text(b, style: st)],
      ),
    );
  }
}
