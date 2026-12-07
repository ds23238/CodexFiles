/// Wochentage als Bitmaske: Montag = Bit 0 … Sonntag = Bit 6.
///
/// Die Nummerierung folgt [DateTime.weekday] (1 = Montag, 7 = Sonntag).
abstract final class Weekdays {
  static const int none = 0;
  static const int all = 0x7F;
  static const int workdays = 0x1F;
  static const int weekend = 0x60;

  static int bit(int weekday) => 1 << (weekday - 1);

  static bool contains(int mask, int weekday) => mask & bit(weekday) != 0;

  static int toggle(int mask, int weekday) => mask ^ bit(weekday);

  static List<int> toList(int mask) => [
    for (var d = DateTime.monday; d <= DateTime.sunday; d++)
      if (contains(mask, d)) d,
  ];
}

/// Ein Wecker. Unveränderlich; Änderungen über [copyWith].
class Alarm {
  const Alarm({
    required this.id,
    required this.hour,
    required this.minute,
    this.weekdays = Weekdays.none,
    this.oneShotDate,
    this.enabled = true,
    this.label = '',
    this.soundId = defaultSoundId,
    this.vibrate = true,
    this.gradualVolumeSeconds = 0,
    this.snoozeMinutes,
    this.skipUntil,
    this.snoozedUntil,
    this.sortOrder = 0,
  }) : assert(hour >= 0 && hour < 24),
       assert(minute >= 0 && minute < 60);

  static const String defaultSoundId = 'builtin:morgenrot';
  static const int maxLabelLength = 60;

  final int id;
  final int hour;
  final int minute;

  /// Wiederholung als [Weekdays]-Bitmaske; 0 bedeutet einmalig.
  final int weekdays;

  /// Nur für einmalige Wecker: festes Datum (UTC-Mitternacht als Datumsträger).
  final DateTime? oneShotDate;

  final bool enabled;
  final String label;

  /// `builtin:<name>`, `file:<interner Pfad>` oder `silent`.
  final String soundId;
  final bool vibrate;

  /// Dauer des Lautstärkeanstiegs; 0 = sofort volle Lautstärke.
  final int gradualVolumeSeconds;

  /// Individuelle Schlummerdauer; `null` = globale Einstellung.
  final int? snoozeMinutes;

  /// Alle Auftreten bis einschließlich dieses Zeitpunkts werden übersprungen.
  final DateTime? skipUntil;

  /// Geschlummert bis (UTC).
  final DateTime? snoozedUntil;

  final int sortOrder;

  bool get isRepeating => weekdays != Weekdays.none;

  Alarm copyWith({
    int? id,
    int? hour,
    int? minute,
    int? weekdays,
    DateTime? Function()? oneShotDate,
    bool? enabled,
    String? label,
    String? soundId,
    bool? vibrate,
    int? gradualVolumeSeconds,
    int? Function()? snoozeMinutes,
    DateTime? Function()? skipUntil,
    DateTime? Function()? snoozedUntil,
    int? sortOrder,
  }) => Alarm(
    id: id ?? this.id,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    weekdays: weekdays ?? this.weekdays,
    oneShotDate: oneShotDate != null ? oneShotDate() : this.oneShotDate,
    enabled: enabled ?? this.enabled,
    label: label ?? this.label,
    soundId: soundId ?? this.soundId,
    vibrate: vibrate ?? this.vibrate,
    gradualVolumeSeconds: gradualVolumeSeconds ?? this.gradualVolumeSeconds,
    snoozeMinutes: snoozeMinutes != null ? snoozeMinutes() : this.snoozeMinutes,
    skipUntil: skipUntil != null ? skipUntil() : this.skipUntil,
    snoozedUntil: snoozedUntil != null ? snoozedUntil() : this.snoozedUntil,
    sortOrder: sortOrder ?? this.sortOrder,
  );

  @override
  bool operator ==(Object other) =>
      other is Alarm &&
      other.id == id &&
      other.hour == hour &&
      other.minute == minute &&
      other.weekdays == weekdays &&
      other.oneShotDate == oneShotDate &&
      other.enabled == enabled &&
      other.label == label &&
      other.soundId == soundId &&
      other.vibrate == vibrate &&
      other.gradualVolumeSeconds == gradualVolumeSeconds &&
      other.snoozeMinutes == snoozeMinutes &&
      other.skipUntil == skipUntil &&
      other.snoozedUntil == snoozedUntil &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(
    id,
    hour,
    minute,
    weekdays,
    oneShotDate,
    enabled,
    label,
    soundId,
    vibrate,
    gradualVolumeSeconds,
    snoozeMinutes,
    skipUntil,
    snoozedUntil,
    sortOrder,
  );

  @override
  String toString() =>
      'Alarm($id, ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}, '
      'days=$weekdays, enabled=$enabled)';
}
