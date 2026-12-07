/// Web-Implementierung: keine systemweiten Benachrichtigungen. Das Klingeln
/// geschieht in der App selbst; der Weckbildschirm ist sichtbar, solange der
/// Tab offen ist.
Future<void> setupDesktopNotifications() async {}

class DesktopNotificationHandle {
  const DesktopNotificationHandle._();

  Future<void> close() async {}
}

Future<DesktopNotificationHandle?> showDesktopNotification({
  required String title,
  required String body,
  List<String> actions = const [],
  void Function(int index)? onAction,
  void Function()? onClick,
}) async => null;
