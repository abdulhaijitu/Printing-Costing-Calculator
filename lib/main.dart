import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import 'core/buy.dart';
import 'core/license.dart';
import 'l10n/strings.dart';
import 'state.dart';
import 'ui/company_screen.dart';
import 'ui/update_dialog.dart';
import 'ui/history_screen.dart';
import 'ui/upgrade_screen.dart';
import 'ui/home_screen.dart';
import 'ui/rates_screen.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.init();
  runApp(const CostingApp());
}

class CostingApp extends StatefulWidget {
  const CostingApp({super.key});

  @override
  State<CostingApp> createState() => _CostingAppState();
}

class _CostingAppState extends State<CostingApp> {
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    _listenForActivateLinks();
  }

  /// pcc://activate?key=PCC1-... arrives from the "Add to app" button on the
  /// payment return page. The key is verified offline like a typed one.
  void _listenForActivateLinks() {
    final links = AppLinks();
    // Cold start: the link that launched the app.
    links.getInitialLink().then((uri) {
      if (uri != null) _handleLink(uri);
    }).catchError((_) {});
    // Warm start: the app was already running.
    _links = links.uriLinkStream.listen(_handleLink, onError: (_) {});
  }

  Future<void> _handleLink(Uri uri) async {
    final key = licenseKeyFromLink(uri);
    if (key == null) return;
    final r = await app.activateWithKey(key);
    final msg = switch (r.status) {
      LicenseStatus.ok => L10n.t('keyOk'),
      LicenseStatus.malformed => L10n.t('keyMalformed'),
      LicenseStatus.badSignature => L10n.t('keyBadSig'),
      LicenseStatus.expired =>
        '${L10n.t('keyExpired')} ${L10n.date(r.expiry!)}',
    };
    messengerKey.currentState
      ?..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (_, __) => MaterialApp(
        title: L10n.t('appTitle'),
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messengerKey,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF1E5AA8),
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(), isDense: true),
        ),
        home: const RootShell(),
      ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});
  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    // Runs after the first frame; silently does nothing when offline.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final u = await app.maybeCheckForUpdate();
      if (u != null && mounted) await showUpdateDialog(context, u);
    });
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: app, builder: (c, _) => _scaffold(c));

  Widget _scaffold(BuildContext context) {
    const pages = [
      HomeScreen(),
      HistoryScreen(),
      RatesScreen(),
      CompanyScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.t('appTitle')),
        actions: [
          IconButton(
            tooltip: L10n.t('upgrade'),
            icon: Icon(app.isPro
                ? Icons.workspace_premium
                : Icons.workspace_premium_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const UpgradeScreen())),
          ),
          TextButton(
            onPressed: () => app.setBangla(!L10n.bn),
            child: Text(L10n.bn ? 'EN' : 'বাংলা'),
          ),
        ],
      ),
      body: pages[_i],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined), label: L10n.t('home')),
          NavigationDestination(
              icon: const Icon(Icons.history), label: L10n.t('history')),
          NavigationDestination(
              icon: const Icon(Icons.tune), label: L10n.t('rates')),
          NavigationDestination(
              icon: const Icon(Icons.business), label: L10n.t('company')),
        ],
      ),
    );
  }
}
