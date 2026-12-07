import 'dart:js_util' as js_util;

/// Web-Implementierung: liest die IANA-Zeitzone aus der Browser-API
/// `Intl.DateTimeFormat().resolvedOptions().timeZone`.
Future<String> detectLocalTimeZoneName() async {
  final intl = js_util.getProperty(js_util.globalThis, 'Intl');
  final ctor = js_util.getProperty(intl, 'DateTimeFormat');
  final format = js_util.callConstructor(ctor, const []);
  final options = js_util.callMethod(format, 'resolvedOptions', const []);
  return js_util.getProperty(options, 'timeZone') as String;
}
