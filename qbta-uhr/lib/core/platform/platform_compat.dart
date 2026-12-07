/// Plattformerkenung ohne `dart:io`, damit der Code auch für Web kompiliert.
///
/// Die Implementierung wird über Conditional Imports gewählt: Auf
/// IO-Plattformen (Android, Linux, Windows) wird `dart:io` genutzt, im Web
/// liefern alle Getter `false` bzw. Web-Werte.
export 'platform_compat_io.dart' if (dart.library.html) 'platform_compat_web.dart';
