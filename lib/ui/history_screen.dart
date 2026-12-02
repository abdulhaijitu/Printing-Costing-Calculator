import 'package:flutter/material.dart';

import '../state.dart';
import 'estimate_list.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => EstimateList(items: app.history),
      );
}
