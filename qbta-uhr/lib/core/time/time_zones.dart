import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'local_timezone.dart';

/// Version der gebündelten IANA-Zeitzonendatenbank (siehe
/// `package:timezone/data/latest_all.dart`). Wird unter „Info“ angezeigt.
const String bundledTzdataVersion = '2025c';

bool _initialized = false;

/// Lädt die gebündelte Zeitzonendatenbank (offline).
void ensureTimeZoneDatabase() {
  if (_initialized) return;
  tzdata.initializeTimeZones();
  _initialized = true;
}

/// Ermittelt die Zeitzone des Systems und setzt sie als lokale Zone.
///
/// Fällt auf UTC zurück, falls die Systemzone unbekannt ist.
Future<tz.Location> initLocalTimeZone() async {
  ensureTimeZoneDatabase();
  tz.Location location;
  try {
    location = tz.getLocation(await detectLocalTimeZoneName());
  } catch (_) {
    location = tz.UTC;
  }
  tz.setLocalLocation(location);
  return location;
}

/// Offset einer Zone zu einem Zeitpunkt.
Duration offsetAt(tz.Location location, DateTime instantUtc) =>
    location.timeZone(instantUtc.millisecondsSinceEpoch).offset;

/// Unterschied zwischen zwei Zonen zum Zeitpunkt [instantUtc].
Duration offsetDifference(tz.Location from, tz.Location to, DateTime instantUtc) =>
    offsetAt(to, instantUtc) - offsetAt(from, instantUtc);

/// Aktuell gültige lokale Zone.
tz.Location currentZone() => tz.local;

String currentZoneName() => tz.local.name;

/// Prüft, ob sich die Systemzeitzone geändert hat, und übernimmt sie.
/// Liefert `true` bei einer Änderung.
Future<bool> refreshLocalTimeZone() async {
  final before = tz.local.name;
  final after = (await initLocalTimeZone()).name;
  return before != after;
}
