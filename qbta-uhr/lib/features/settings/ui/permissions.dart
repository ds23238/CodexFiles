import '../../../core/platform/platform_compat.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/platform/android/android_bridge.dart';

/// Prüft beim ersten Wecker die nötigen Android-Berechtigungen und erklärt
/// sie (Just-in-time, keine Dauernörgelei; docs/PLAN.md, Abschnitt 3).
Future<void> ensureAlarmPermissions(BuildContext context, WidgetRef ref, {bool force = false}) async {
  if (!isAndroidPlatform) return;
  final settings = ref.read(settingsProvider);
  var status = await AndroidBridge.permissionStatus();
  if (!status.notifications) {
    await AndroidBridge.requestNotificationPermission();
    status = await AndroidBridge.permissionStatus();
  }
  if (!force && settings.permissionsIntroShown && status.allGranted) return;
  if (!force && status.allGranted && !status.aggressiveVendor) {
    await ref.read(settingsProvider.notifier).setValue('permissionsIntroShown', true);
    return;
  }
  if (!context.mounted) return;
  await showDialog<void>(context: context, builder: (_) => const PermissionsDialog());
  await ref.read(settingsProvider.notifier).setValue('permissionsIntroShown', true);
}

class PermissionsDialog extends StatefulWidget {
  const PermissionsDialog({super.key});

  @override
  State<PermissionsDialog> createState() => _PermissionsDialogState();
}

class _PermissionsDialogState extends State<PermissionsDialog> with WidgetsBindingObserver {
  AndroidPermissionStatus? _status;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final s = await AndroidBridge.permissionStatus();
    if (mounted) setState(() => _status = s);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = _status;
    Widget row(String title, String body, bool ok, String settings) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        ok ? Icons.check_circle : Icons.error_outline,
        color: ok ? Colors.green : Theme.of(context).colorScheme.error,
      ),
      title: Text(title),
      subtitle: Text(body),
      trailing: ok ? null : TextButton(onPressed: () => AndroidBridge.openSettings(settings), child: Text(l.open)),
    );
    return AlertDialog(
      title: Text(l.permissionsTitle),
      content: s == null
          ? const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.permissionsIntro),
                  const SizedBox(height: 8),
                  row(l.permNotifications, l.permNotificationsBody, s.notifications, 'notifications'),
                  row(l.permExactAlarms, l.permExactAlarmsBody, s.exactAlarms, 'exactAlarms'),
                  row(l.permFullScreen, l.permFullScreenBody, s.fullScreenIntent, 'fullScreen'),
                  if (s.aggressiveVendor || !s.ignoringBatteryOptimizations)
                    row(
                      l.permBattery,
                      s.aggressiveVendor ? l.permBatteryVendorBody(s.manufacturer) : l.permBatteryBody,
                      s.ignoringBatteryOptimizations,
                      'battery',
                    ),
                ],
              ),
            ),
      actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.done))],
    );
  }
}
