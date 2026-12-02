import 'package:flutter/material.dart';

import '../core/update.dart';
import '../data/updater.dart';
import '../l10n/strings.dart';

/// Shows "new version available"; on accept, downloads with progress and
/// opens the installer. Returns when the dialog is closed.
Future<void> showUpdateDialog(BuildContext context, UpdateInfo u) async {
  final notes = L10n.bn ? u.notesBn : u.notesEn;
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('${L10n.t('updateAvailable')} ${L10n.digits(u.version)}'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (notes.isNotEmpty) Text(notes),
            if (notes.isNotEmpty) const SizedBox(height: 12),
            Text(L10n.t('updateHint'),
                style: Theme.of(ctx).textTheme.bodySmall),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(L10n.t('later'))),
        FilledButton.icon(
            icon: const Icon(Icons.system_update),
            onPressed: () => Navigator.pop(ctx, true),
            label: Text(L10n.t('updateNow'))),
      ],
    ),
  );
  if (go != true || !context.mounted) return;
  await _downloadAndInstall(context, u);
}

Future<void> _downloadAndInstall(BuildContext context, UpdateInfo u) async {
  final progress = ValueNotifier<double>(0);
  // Non-dismissable progress dialog.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(L10n.t('downloading')),
        content: ValueListenableBuilder<double>(
          valueListenable: progress,
          builder: (_, p, __) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(value: p < 0 ? null : p),
              const SizedBox(height: 8),
              Text(p < 0 ? '…' : '${L10n.digits((p * 100).round().toString())}%'),
            ],
          ),
        ),
      ),
    ),
  );

  String? err;
  var opened = false;
  try {
    final f = await downloadUpdate(u, onProgress: (p) => progress.value = p);
    opened = await launchInstaller(f);
    if (!opened) err = L10n.t('installOpenFailed');
  } on UpdateDownloadError catch (e) {
    err = e.reason == 'checksum'
        ? L10n.t('updateChecksumFailed')
        : L10n.t('updateNetworkFailed');
  } catch (_) {
    err = L10n.t('updateNetworkFailed');
  }
  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pop(); // progress dialog
  if (err != null) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
  }
}
