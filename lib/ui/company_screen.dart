import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/company.dart';
import '../l10n/strings.dart';
import '../state.dart';
import 'upgrade_screen.dart';

class CompanyScreen extends StatefulWidget {
  const CompanyScreen({super.key});
  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _phone;
  String? _logo;

  @override
  void initState() {
    super.initState();
    final c = app.company;
    _name = TextEditingController(text: c.name);
    _address = TextEditingController(text: c.address);
    _phone = TextEditingController(text: c.phone);
    _logo = c.logoBase64;
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final f = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 85);
    if (f == null) return;
    final bytes = await f.readAsBytes();
    setState(() => _logo = base64Encode(bytes));
  }

  Future<void> _save() async {
    await app.saveCompany(CompanyProfile(
      name: _name.text.trim(),
      address: _address.text.trim(),
      phone: _phone.text.trim(),
      logoBase64: _logo,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(L10n.t('saved'))));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) {
        final pro = app.isPro;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!pro)
              Card(
                color: Theme.of(ctx).colorScheme.secondaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(L10n.t('proOnly')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(ctx,
                      MaterialPageRoute(builder: (_) => const UpgradeScreen())),
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              enabled: pro,
              decoration: InputDecoration(labelText: L10n.t('companyName')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _address,
              enabled: pro,
              maxLines: 2,
              decoration: InputDecoration(labelText: L10n.t('address')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              enabled: pro,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: L10n.t('phone')),
            ),
            const SizedBox(height: 16),
            Text(L10n.t('logo'), style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_logo != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Image.memory(base64Decode(_logo!), height: 80),
              ),
            Row(children: [
              OutlinedButton.icon(
                onPressed: pro ? _pickLogo : null,
                icon: const Icon(Icons.image_outlined),
                label: Text(L10n.t('pickLogo')),
              ),
              const SizedBox(width: 8),
              if (_logo != null)
                TextButton(
                  onPressed: pro ? () => setState(() => _logo = null) : null,
                  child: Text(L10n.t('removeLogo')),
                ),
            ]),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: pro ? _save : null,
              child: Text(L10n.t('save')),
            ),
          ],
        );
      },
    );
  }
}
