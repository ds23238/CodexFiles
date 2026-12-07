import 'package:flutter/foundation.dart';

/// Art eines geplanten bzw. klingelnden Ereignisses.
enum RingKind { alarm, timer }

/// Eindeutiger Schlüssel eines klingelnden Elements.
@immutable
class RingKey {
  const RingKey(this.kind, this.id);

  factory RingKey.fromMap(Map<Object?, Object?> m) =>
      RingKey(RingKind.values.byName(m['kind']! as String), (m['id']! as num).toInt());

  final RingKind kind;
  final int id;

  @override
  bool operator ==(Object other) => other is RingKey && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => '${kind.name}#$id';
}

/// Ein an die Plattform übergebener Auslösezeitpunkt.
///
/// Die Plattform plant ausschließlich, was hier übergeben wird. Die Liste wird
/// bei jeder Änderung vollständig ersetzt (Datenbank = Quelle der Wahrheit).
@immutable
class ScheduleItem {
  const ScheduleItem({
    required this.key,
    required this.triggerAtUtc,
    required this.title,
    this.soundId = 'silent',
    this.vibrate = false,
    this.gradualVolumeSeconds = 0,
    this.silenceAfterMinutes = 10,
    this.snoozeMinutes = 10,
    this.volume = 1,
    this.isUpcomingNotice = false,
    this.alarmTimeUtc,
    this.volumeButtons = 'volume',
  });

  final RingKey key;
  final DateTime triggerAtUtc;

  /// Label oder Standardtext, bereits lokalisiert.
  final String title;
  final String soundId;
  final bool vibrate;
  final int gradualVolumeSeconds;

  /// 0 = nie automatisch verstummen.
  final int silenceAfterMinutes;
  final int snoozeMinutes;
  final double volume;

  /// Hinweis „Bevorstehender Wecker“ statt Klingeln.
  final bool isUpcomingNotice;

  /// Bei [isUpcomingNotice]: eigentliche Weckzeit.
  final DateTime? alarmTimeUtc;

  /// Android: Wirkung der Lautstärketasten beim Klingeln
  /// (`volume`, `snooze`, `dismiss`).
  final String volumeButtons;

  Map<String, Object?> toMap() => {
    'kind': key.kind.name,
    'id': key.id,
    'triggerAtUtcMs': triggerAtUtc.millisecondsSinceEpoch,
    'title': title,
    'soundId': soundId,
    'vibrate': vibrate,
    'gradualVolumeSeconds': gradualVolumeSeconds,
    'silenceAfterMinutes': silenceAfterMinutes,
    'snoozeMinutes': snoozeMinutes,
    'volume': volume,
    'isUpcomingNotice': isUpcomingNotice,
    'alarmTimeUtcMs': alarmTimeUtc?.millisecondsSinceEpoch,
    'volumeButtons': volumeButtons,
  };

  static ScheduleItem fromMap(Map<Object?, Object?> m) => ScheduleItem(
    key: RingKey.fromMap(m),
    triggerAtUtc: DateTime.fromMillisecondsSinceEpoch((m['triggerAtUtcMs']! as num).toInt(), isUtc: true),
    title: m['title'] as String? ?? '',
    soundId: m['soundId'] as String? ?? 'silent',
    vibrate: m['vibrate'] as bool? ?? false,
    gradualVolumeSeconds: (m['gradualVolumeSeconds'] as num?)?.toInt() ?? 0,
    silenceAfterMinutes: (m['silenceAfterMinutes'] as num?)?.toInt() ?? 10,
    snoozeMinutes: (m['snoozeMinutes'] as num?)?.toInt() ?? 10,
    volume: (m['volume'] as num?)?.toDouble() ?? 1,
    isUpcomingNotice: m['isUpcomingNotice'] as bool? ?? false,
    alarmTimeUtc: m['alarmTimeUtcMs'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch((m['alarmTimeUtcMs']! as num).toInt(), isUtc: true),
    volumeButtons: m['volumeButtons'] as String? ?? 'volume',
  );

  @override
  bool operator ==(Object other) => other is ScheduleItem && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => Object.hashAll(toMap().values);
}

enum PlatformEventType {
  alarmFired,
  alarmDismissed,
  alarmSnoozed,
  alarmSkipped,
  alarmMissed,
  timerFired,
  timerDismissed,
  timerAddMinute,
  timerPause,
  timerResume,
  timerReset,
  stopwatchPause,
  stopwatchResume,
  stopwatchLap,
  stopwatchReset,
  openTab,
}

/// Ereignis, das außerhalb der Flutter-UI entstanden ist (Benachrichtigung,
/// Weckbildschirm, nativer Planer).
@immutable
class PlatformEvent {
  const PlatformEvent(this.type, {this.id = 0, required this.atUtc, this.untilUtc});

  factory PlatformEvent.fromMap(Map<Object?, Object?> m) => PlatformEvent(
    PlatformEventType.values.byName(m['type']! as String),
    id: (m['id'] as num?)?.toInt() ?? 0,
    atUtc: DateTime.fromMillisecondsSinceEpoch((m['atUtcMs']! as num).toInt(), isUtc: true),
    untilUtc: m['untilUtcMs'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch((m['untilUtcMs']! as num).toInt(), isUtc: true),
  );

  final PlatformEventType type;
  final int id;
  final DateTime atUtc;

  /// Bei [PlatformEventType.alarmSnoozed]/[PlatformEventType.alarmSkipped].
  final DateTime? untilUtc;

  Map<String, Object?> toMap() => {
    'type': type.name,
    'id': id,
    'atUtcMs': atUtc.millisecondsSinceEpoch,
    'untilUtcMs': untilUtc?.millisecondsSinceEpoch,
  };

  @override
  String toString() => 'PlatformEvent(${type.name}, $id)';
}

/// Zustand laufender Timer und Stoppuhr für Benachrichtigungen (Android) bzw.
/// Tray-Tooltip (Desktop).
@immutable
class OngoingState {
  const OngoingState({this.timers = const [], this.stopwatch});

  final List<OngoingTimer> timers;
  final OngoingStopwatch? stopwatch;

  Map<String, Object?> toMap() => {
    'timers': [for (final t in timers) t.toMap()],
    'stopwatch': stopwatch?.toMap(),
  };
}

@immutable
class OngoingTimer {
  const OngoingTimer({required this.id, required this.title, required this.paused, this.endsAtUtc, this.remaining});

  final int id;
  final String title;
  final bool paused;
  final DateTime? endsAtUtc;
  final Duration? remaining;

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'paused': paused,
    'endsAtUtcMs': endsAtUtc?.millisecondsSinceEpoch,
    'remainingMs': remaining?.inMilliseconds,
  };
}

@immutable
class OngoingStopwatch {
  const OngoingStopwatch({
    required this.title,
    required this.running,
    required this.elapsed,
    this.startedAtUtc,
    this.laps = 0,
  });

  final String title;
  final bool running;
  final Duration elapsed;
  final DateTime? startedAtUtc;
  final int laps;

  Map<String, Object?> toMap() => {
    'title': title,
    'running': running,
    'elapsedMs': elapsed.inMilliseconds,
    'startedAtUtcMs': startedAtUtc?.millisecondsSinceEpoch,
    'laps': laps,
  };
}

/// Lokalisierte Texte, die native Benachrichtigungen benötigen.
@immutable
class NativeStrings {
  const NativeStrings(this.values);

  final Map<String, String> values;
}

/// Plattformschnittstelle (Port). Implementierungen: `AndroidBridge`,
/// `DesktopBridge` und `NoopBridge` (Tests).
abstract interface class PlatformBridge {
  /// Ereignisse, die eintreffen, während die App läuft.
  Stream<PlatformEvent> get events;

  /// Systemzeit oder Zeitzone wurde geändert (bzw. Rückkehr aus Standby):
  /// Zeitzone neu ermitteln und neu planen.
  Stream<void> get systemChanges;

  /// Klingelnde Elemente, die in dieser Engine angezeigt werden sollen
  /// (Desktop). Auf Android zeigt `RingingActivity` den Weckbildschirm.
  ValueListenable<List<ScheduleItem>> get ringing;

  /// Holt Ereignisse ab, die entstanden sind, während die App nicht lief.
  Future<List<PlatformEvent>> takePendingEvents();

  /// Ersetzt alle geplanten Auslösezeitpunkte.
  Future<void> applySchedule(List<ScheduleItem> items);

  Future<void> updateOngoing(OngoingState state);

  /// Übergibt lokalisierte Texte für native Benachrichtigungen.
  Future<void> setStrings(NativeStrings strings);

  /// Klingeln beenden.
  Future<void> dismiss(RingKey key);

  /// Wecker schlummern lassen.
  Future<void> snooze(RingKey key);

  /// Timer um eine Minute verlängern (aus dem Klingelzustand heraus).
  Future<void> addMinute(RingKey key);

  /// Spielt einen Ton zur Vorschau ab (`null` = stoppen).
  Future<void> preview(String? soundId);
}

/// Ersatz für Tests und nicht unterstützte Plattformen.
class NoopBridge implements PlatformBridge {
  final List<List<ScheduleItem>> applied = [];
  final ValueNotifier<List<ScheduleItem>> _ringing = ValueNotifier(const []);

  @override
  Stream<PlatformEvent> get events => const Stream.empty();

  @override
  Stream<void> get systemChanges => const Stream.empty();

  @override
  ValueListenable<List<ScheduleItem>> get ringing => _ringing;

  @override
  Future<List<PlatformEvent>> takePendingEvents() async => const [];

  @override
  Future<void> applySchedule(List<ScheduleItem> items) async => applied.add(items);

  @override
  Future<void> updateOngoing(OngoingState state) async {}

  @override
  Future<void> setStrings(NativeStrings strings) async {}

  @override
  Future<void> dismiss(RingKey key) async {}

  @override
  Future<void> snooze(RingKey key) async {}

  @override
  Future<void> addMinute(RingKey key) async {}

  @override
  Future<void> preview(String? soundId) async {}
}
