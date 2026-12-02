import 'package:flutter/material.dart';

import '../core/calculator.dart';
import '../core/models.dart';
import '../core/rates.dart';
import '../core/sections.dart';
import '../l10n/strings.dart';
import '../state.dart';

Future<CostLine?> showLineSheet(BuildContext context,
    {required int quantity, CostLine? existing}) {
  return showModalBottomSheet<CostLine>(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: LineSheet(quantity: quantity, existing: existing),
    ),
  );
}

class LineSheet extends StatefulWidget {
  final int quantity;
  final CostLine? existing;
  const LineSheet({super.key, required this.quantity, this.existing});

  @override
  State<LineSheet> createState() => _LineSheetState();
}

class _LineSheetState extends State<LineSheet> {
  final _form = GlobalKey<FormState>();
  late String _section;
  late final TextEditingController _note;
  late final TextEditingController _amount;

  // helper inputs
  String _machine = kMachines.first;
  String _lam = kLamTypes.first;
  bool _paperReam = true;
  int? _paperIdx; // index into app.rates.papers, null = manual rate
  final _plates = TextEditingController(text: '1');
  final _w = TextEditingController();
  final _h = TextEditingController();
  final _rate = TextEditingController();
  final _units = TextEditingController();
  final _waste = TextEditingController(text: '0');
  String? _hint;

  @override
  void initState() {
    super.initState();
    _section = widget.existing?.section ?? 'design';
    _note = TextEditingController(text: widget.existing?.note ?? '');
    _amount = TextEditingController(
        text: widget.existing == null ? '' : '${widget.existing!.amount}');
  }

  @override
  void dispose() {
    for (final c in [_note, _amount, _plates, _w, _h, _rate, _units, _waste]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _hasHelper => const {'plate', 'printing', 'lamination', 'paper'}
      .contains(_section);

  void _calc() {
    final r = app.rates;
    double? result;
    String? hint;
    switch (_section) {
      case 'plate':
        final n = parseNum(_plates.text);
        if (n != null) result = plateCost(r, _machine, n.floor());
      case 'printing':
        final n = parseNum(_plates.text);
        if (n != null) {
          final p = n.floor();
          final a = printingMinCost(r, _machine, p);
          final b = printingPerThousandCost(r, _machine, p, widget.quantity);
          result = printingCost(r, _machine, p, widget.quantity);
          hint = '${L10n.t('minCharge')}: ${L10n.money(a)} | '
              '${L10n.t('perThousand')}: ${L10n.money(b)}\n${L10n.t('usedHigher')}';
        }
      case 'lamination':
        final w = parseNum(_w.text), h = parseNum(_h.text);
        if (w != null && h != null) {
          result = laminationCost(
              r.lamination[_lam] ?? 0, w, h, widget.quantity);
        }
      case 'paper':
        final rate = parseNum(_rate.text), u = parseNum(_units.text);
        final wst = parseNum(_waste.text) ?? 0;
        if (rate != null && u != null) {
          result = paperCost(rate, u, wastagePercent: wst);
        }
    }
    if (result == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(L10n.t('invalid'))));
      return;
    }
    final v = result;
    setState(() {
      _hint = hint;
      _amount.text = v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';
    });
  }

  Widget _num(TextEditingController c, String label, {bool decimal = true}) =>
      TextField(
        controller: c,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        decoration: InputDecoration(labelText: label),
      );

  Widget _drop<T>(String label, T value, List<T> items, String Function(T) name,
          ValueChanged<T> onChanged) =>
      DropdownButtonFormField<T>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final i in items)
            DropdownMenuItem(value: i, child: Text(name(i))),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      );

  List<Widget> _helper() {
    switch (_section) {
      case 'plate':
      case 'printing':
        return [
          _drop<String>(L10n.t('machine'), _machine, kMachines, (m) => m,
              (v) => setState(() => _machine = v)),
          const SizedBox(height: 8),
          _num(_plates, L10n.t('plates'), decimal: false),
        ];
      case 'lamination':
        return [
          _drop<String>(L10n.t('lamType'), _lam, kLamTypes, (m) => L10n.t(m),
              (v) => setState(() => _lam = v)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _num(_w, L10n.t('width'))),
            const SizedBox(width: 8),
            Expanded(child: _num(_h, L10n.t('height'))),
          ]),
        ];
      case 'paper':
        final papers = app.rates.papers;
        return [
          if (papers.isNotEmpty) ...[
            DropdownButtonFormField<int>(
              initialValue: _paperIdx ?? -1,
              isExpanded: true,
              decoration: InputDecoration(labelText: L10n.t('pickPaper')),
              items: [
                DropdownMenuItem(value: -1, child: Text(L10n.t('manualRate'))),
                for (var i = 0; i < papers.length; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                        '${papers[i].name} — ${L10n.money(papers[i].rate)}/${L10n.t(papers[i].perReam ? 'ream' : 'sheet')}',
                        overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() {
                if (v == null || v < 0) {
                  _paperIdx = null;
                  return;
                }
                final p = papers[v];
                _paperIdx = v;
                _paperReam = p.perReam;
                _rate.text = L10n.plain(p.rate);
                if (_note.text.trim().isEmpty) _note.text = p.name;
              }),
            ),
            const SizedBox(height: 8),
          ],
          _drop<bool>(L10n.t('paperUnit'), _paperReam, const [true, false],
              (b) => L10n.t(b ? 'ream' : 'sheet'),
              (v) => setState(() => _paperReam = v)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _num(_rate, L10n.t('rate'))),
            const SizedBox(width: 8),
            Expanded(child: _num(_units, L10n.t('units'))),
          ]),
          const SizedBox(height: 8),
          _num(_waste, L10n.t('wastage')),
        ];
    }
    return const [];
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
        context,
        CostLine(
          section: _section,
          note: _note.text.trim(),
          amount: round2(parseNum(_amount.text)!),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _drop<String>(
                  L10n.t('section'),
                  _section,
                  [for (final s in kSections) s.key],
                  L10n.section,
                  (v) => setState(() {
                        _section = v;
                        _hint = null;
                      })),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                decoration: InputDecoration(labelText: L10n.t('note')),
              ),
              if (_hasHelper) ...[
                const SizedBox(height: 16),
                Text(L10n.t('autoCalc'),
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                ..._helper(),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _calc,
                  icon: const Icon(Icons.calculate),
                  label: Text(L10n.t('calculate')),
                ),
                if (_hint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_hint!, style: Theme.of(context).textTheme.bodySmall),
                  ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: L10n.t('amount')),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return L10n.t('required');
                  return parseNum(v) == null ? L10n.t('invalid') : null;
                },
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _save, child: Text(L10n.t('save'))),
            ],
          ),
        ),
      ),
    );
  }
}
