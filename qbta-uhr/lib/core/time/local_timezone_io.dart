import 'package:flutter_timezone/flutter_timezone.dart';

/// IO-Implementierung über das flutter_timezone-Plugin.
Future<String> detectLocalTimeZoneName() async {
  final info = await FlutterTimezone.getLocalTimezone();
  return info.identifier;
}
