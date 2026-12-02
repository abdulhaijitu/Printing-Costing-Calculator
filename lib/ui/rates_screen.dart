import 'package:flutter/material.dart';

import '../core/calculator.dart';
import '../core/rates.dart';
import '../l10n/strings.dart';
import '../state.dart';

class RatesScreen extends StatefulWidget {
  const RatesScreen({super.key});
  @override
  State<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends State<RatesScreen> {
  final _form = GlobalKey<FormState>();
  final Map<String, TextEditingController> _c = {};
  late List<PaperRate> _papers = List.of(app.rates.papers);

  TextEditingController _ctl(String group, String key, double v) =>
      _c.putIfAbsent(
          '$group|$key', () => TextEditingController(text: L10n.plain(v)));

  void _load(Rates r) {
    for (final c in _c.values) {
      c.dispose();
    }
    _c.clear();
    setState(() => _papers = List.of(r.papers));
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _group(String title, String group, Map<String, double> m,
      List<String> keys, String Function(String) label) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 16),
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      for (final k in keys)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextFormField(
            controller: _ctl(group, k, m[k] ?? 0),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: label(k)),
            validator: (v) => parseNum(v) == null ? L10n.t('invalid') : null,
          ),
        ),
    ]);
  }

  Map<String, double> _read(String group, List<String> keys) => {
        for (final k in keys) k: parseNum(_c['$group|$k']?.text) ?? 0,
      };

  Rates _collect() => Rates(
        plate: _read('plate', kMachines),
        printingMin: _read('pmin', kMachines),
        printingPerThousand: _read('pk', kMachines),
        lamination: _read('lam', kLamTypes),
        papers: _papers,
      );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await app.saveRates(_collect());
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(L10n.t('saved'))));
  }

  Future<void> _editPaper([int? index]) async {
    final r = await showPaperDialog(context,
        existing: index == null ? null : _papers[index]);
    if (r == null) return;
    setState(() {
      if (index == null) {
        _papers.add(r);
      } else {
        _papers[index] = r;
      }
    });
    // Paper entries are user data; persist them right away so a forgotten
    // "Save" tap does not lose them.
    await app.saveRates(_collect());
  }

  Future<void> _deletePaper(int index) async {
    setState(() => _papers.removeAt(index));
    await app.saveRates(_collect());
  }

  Widget _paperSection() {
    final tt = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 16),
      Text(L10n.t('paperRates'), style: tt.titleMedium),
      const SizedBox(height: 4),
      Text(L10n.t('paperRatesHint'), style: tt.bodySmall),
      const SizedBox(height: 8),
      if (_papers.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(L10n.t('noPapers')),
        ),
      for (var i = 0; i < _papers.length; i++)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(_papers[i].name),
          subtitle: Text(
              '${L10n.money(_papers[i].rate)} / ${L10n.t(_papers[i].perReam ? 'ream' : 'sheet')}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: L10n.t('delete'),
            onPressed: () => _deletePaper(i),
          ),
          onTap: () => _editPaper(i),
        ),
      OutlinedButton.icon(
        onPressed: _editPaper,
        icon: const Icon(Icons.add),
        label: Text(L10n.t('addPaper')),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final r = app.rates;
    String id(String s) => s;
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _paperSection(),
          _group(L10n.t('plateRates'), 'plate', r.plate, kMachines, id),
          _group(L10n.t('printMinRates'), 'pmin', r.printingMin, kMachines, id),
          _group(L10n.t('printKRates'), 'pk', r.printingPerThousand, kMachines, id),
          _group(L10n.t('lamRates'), 'lam', r.lamination, kLamTypes, L10n.t),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(L10n.t('save'))),
          TextButton(
            onPressed: () async {
              // Resets the standard rate card; the user's paper list stays.
              final d = Rates.defaults().copyWith(papers: _papers);
              await app.saveRates(d);
              _load(d);
            },
            child: Text(L10n.t('resetRates')),
          ),
        ],
      ),
    );
  }
}

/// Add / edit one saved paper. Returns null when cancelled.
Future<PaperRate?> showPaperDialog(BuildContext context,
    {PaperRate? existing}) {
  return showDialog<PaperRate>(
    context: context,
    builder: (ctx) => _PaperDialog(existing: existing),
  );
}

class _PaperDialog extends StatefulWidget {
  final PaperRate? existing;
  const _PaperDialog({this.existing});
  @override
  State<_PaperDialog> createState() => _PaperDialogState();
}

class _PaperDialogState extends State<_PaperDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _rate = TextEditingController(
      text: widget.existing == null ? '' : L10n.plain(widget.existing!.rate));
  late bool _perReam = widget.existing?.perReam ?? true;

  @override
  void dispose() {
    _name.dispose();
    _rate.dispose();
    super.dispose();
  }

  void _ok() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
        context,
        PaperRate(
            name: _name.text.trim(),
            rate: parseNum(_rate.text)!,
            perReam: _perReam));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(L10n.t(widget.existing == null ? 'addPaper' : 'editPaper')),
      content: Form(
        key: _form,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: L10n.t('paperName')),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? L10n.t('required') : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _rate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: L10n.t('rate')),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return L10n.t('required');
              return parseNum(v) == null ? L10n.t('invalid') : null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<bool>(
            initialValue: _perReam,
            decoration: InputDecoration(labelText: L10n.t('paperUnit')),
            items: [
              DropdownMenuItem(value: true, child: Text(L10n.t('ream'))),
              DropdownMenuItem(value: false, child: Text(L10n.t('sheet'))),
            ],
            onChanged: (v) => setState(() => _perReam = v ?? true),
          ),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(L10n.t('cancel'))),
        FilledButton(onPressed: _ok, child: Text(L10n.t('save'))),
      ],
    );
  }
}
