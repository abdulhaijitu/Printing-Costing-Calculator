import 'package:flutter/material.dart';

import 'l10n/strings.dart';
import 'state.dart';
import 'ui/company_screen.dart';
import 'ui/history_screen.dart';
import 'ui/upgrade_screen.dart';
import 'ui/home_screen.dart';
import 'ui/rates_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.init();
  runApp(const CostingApp());
}

class CostingApp extends StatelessWidget {
  const CostingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (_, __) => MaterialApp(
        title: L10n.t('appTitle'),
        debugShowCheckedModeBanner: false,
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
