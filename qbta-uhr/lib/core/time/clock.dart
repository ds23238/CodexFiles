/// Injizierbare Zeitquelle.
///
/// Fachlogik fragt Zeit niemals direkt über `DateTime.now()` ab, sondern über
/// eine [Clock]. So lassen sich Sommerzeit-, Zeitzonen- und Uhrsprung-Szenarien
/// deterministisch testen.
abstract interface class Clock {
  /// Aktuelle Wanduhrzeit in UTC.
  DateTime nowUtc();

  /// Monotone Zeit seit einem beliebigen, festen Startpunkt.
  ///
  /// Wird von Änderungen der Systemzeit nicht beeinflusst und eignet sich
  /// daher für Stoppuhr und Timer innerhalb einer laufenden Sitzung.
  Duration monotonic();
}

class SystemClock implements Clock {
  SystemClock() : _stopwatch = Stopwatch()..start();

  final Stopwatch _stopwatch;

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  Duration monotonic() => _stopwatch.elapsed;
}

/// Manuell steuerbare Uhr für Tests.
class FakeClock implements Clock {
  FakeClock(this._now);

  DateTime _now;
  Duration _monotonic = Duration.zero;

  @override
  DateTime nowUtc() => _now;

  @override
  Duration monotonic() => _monotonic;

  /// Lässt Wand- und Monotonuhr gemeinsam vorlaufen.
  void advance(Duration d) {
    _now = _now.add(d);
    _monotonic += d;
  }

  /// Simuliert einen Sprung der Systemzeit (Monotonuhr bleibt stehen).
  void jumpWallClock(Duration d) => _now = _now.add(d);

  set now(DateTime value) => _now = value.toUtc();
}

/// Wanduhrzeit, die innerhalb einer Sitzung über die Monotonuhr
/// fortgeschrieben wird.
///
/// Stoppuhr und Timer verwenden diese Uhr: Stellt jemand während einer
/// laufenden Messung die Systemzeit zurück, bleibt die Messung korrekt (AK-S1).
/// Persistiert werden trotzdem UTC-Zeitpunkte, sodass ein App-Neustart
/// (Neuverankerung an der Wanduhr) laufende Messungen fortsetzt.
///
/// Die Monotonuhr (Dart `Stopwatch`, CLOCK_MONOTONIC) steht während des
/// Ruhezustands still – auf Android im Doze, auf Laptops im Standby. Läuft die
/// Wanduhr der fortgeschriebenen Zeit deshalb um mehr als [_resyncThreshold]
/// davon, wird neu verankert. Sonst lägen neue Timer-Enden in der Vergangenheit
/// und Timer würden sofort mit negativer Zeit klingeln.
class SessionClock implements Clock {
  SessionClock(this._source) : _anchorWall = _source.nowUtc(), _anchorMono = _source.monotonic();

  static const Duration _resyncThreshold = Duration(seconds: 2);

  final Clock _source;
  DateTime _anchorWall;
  Duration _anchorMono;

  @override
  DateTime nowUtc() {
    final mono = _source.monotonic();
    final session = _anchorWall.add(mono - _anchorMono);
    final wall = _source.nowUtc();
    if (wall.difference(session) > _resyncThreshold) {
      _anchorWall = wall;
      _anchorMono = mono;
      return wall;
    }
    return session;
  }

  @override
  Duration monotonic() => _source.monotonic();
}
