/// Dateizugriffe, die nur auf IO-Plattformen möglich sind (Web: Ersatzwerte).
export 'io_access_io.dart' if (dart.library.html) 'io_access_web.dart';
