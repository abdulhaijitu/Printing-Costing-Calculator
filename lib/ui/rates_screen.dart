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

  TextEditingController _ctl(String group, String key, double v) =>
      _c.putIfAbsent('$group|$key', () => TextEditingController(text: '$v'));

  void _load(Rates r) {
    for (final c in _c.values) {
      c.dispose();
    }
    _c.clear();
    setState(() {});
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

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await app.saveRates(Rates(
      plate: _read('plate', kMachines),
      printingMin: _read('pmin', kMachines),
      printingPerThousand: _read('pk', kMachines),
      lamination: _read('lam', kLamTypes),
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(L10n.t('saved'))));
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
          _group(L10n.t('plateRates'), 'plate', r.plate, kMachines, id),
          _group(L10n.t('printMinRates'), 'pmin', r.printingMin, kMachines, id),
          _group(L10n.t('printKRates'), 'pk', r.printingPerThousand, kMachines, id),
          _group(L10n.t('lamRates'), 'lam', r.lamination, kLamTypes, L10n.t),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(L10n.t('save'))),
          TextButton(
            onPressed: () async {
              final d = Rates.defaults();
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
