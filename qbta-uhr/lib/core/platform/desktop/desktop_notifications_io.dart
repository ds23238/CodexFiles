import 'package:local_notifier/local_notifier.dart';

/// IO-Implementierung über das local_notifier-Plugin.
Future<void> setupDesktopNotifications() async {
  await localNotifier.setup(appName: 'QBTA Uhr', shortcutPolicy: ShortcutPolicy.requireCreate);
}

/// Handle einer angezeigten Benachrichtigung.
class DesktopNotificationHandle {
  DesktopNotificationHandle._(this._notification);

  final LocalNotification _notification;

  Future<void> close() => _notification.close();
}

/// Zeigt eine Benachrichtigung mit optionalen Aktionen.
Future<DesktopNotificationHandle?> showDesktopNotification({
  required String title,
  required String body,
  List<String> actions = const [],
  void Function(int index)? onAction,
  void Function()? onClick,
}) async {
  final n = LocalNotification(
    title: title,
    body: body,
    actions: [for (final a in actions) LocalNotificationAction(text: a)],
  );
  n.onClickAction = onAction;
  n.onClick = onClick;
  await n.show();
  return DesktopNotificationHandle._(n);
}
