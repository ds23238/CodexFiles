enum TimerStatus { idle, running, paused, ringing }

/// Ein Countdown-Timer. Unveränderlich; alle Übergänge liefern neue Instanzen.
///
/// Laufende Timer speichern ihren Endzeitpunkt als UTC-Wanduhrzeit, damit sie
/// App-Neustarts überleben. Innerhalb einer Sitzung wird „jetzt“ von einer an
/// die Monotonuhr gekoppelten Uhr geliefert (siehe `SessionClock`).
class CountdownTimer {
  const CountdownTimer({
    required this.id,
    required this.duration,
    this.label = '',
    this.status = TimerStatus.idle,
    this.endsAtUtc,
    this.remaining,
    this.soundId = defaultSoundId,
    this.sortOrder = 0,
  });

  static const String defaultSoundId = 'builtin:kuechenuhr';
  static const Duration maxDuration = Duration(hours: 99, minutes: 59, seconds: 59);
  static const int maxConcurrent = 20;

  final int id;
  final String label;

  /// Ursprünglich eingestellte Dauer (wird durch „+1:00“ erhöht).
  final Duration duration;
  final TimerStatus status;

  /// Endzeitpunkt bei [TimerStatus.running] und [TimerStatus.ringing].
  final DateTime? endsAtUtc;

  /// Restzeit bei [TimerStatus.paused].
  final Duration? remaining;
  final String soundId;
  final int sortOrder;

  bool get isActive => status == TimerStatus.running || status == TimerStatus.ringing;

  /// Restzeit zum Zeitpunkt [nowUtc]; nach Ablauf negativ.
  Duration remainingAt(DateTime nowUtc) => switch (status) {
    TimerStatus.idle => duration,
    TimerStatus.paused => remaining ?? duration,
    TimerStatus.running || TimerStatus.ringing => endsAtUtc!.difference(nowUtc),
  };

  /// Fortschritt 0…1 (1 = abgelaufen).
  double progressAt(DateTime nowUtc) {
    if (duration <= Duration.zero) return 1;
    final left = remainingAt(nowUtc);
    if (left <= Duration.zero) return 1;
    return 1 - left.inMicroseconds / duration.inMicroseconds;
  }

  bool isExpiredAt(DateTime nowUtc) => status == TimerStatus.running && !endsAtUtc!.isAfter(nowUtc);

  CountdownTimer start(DateTime nowUtc) => switch (status) {
    TimerStatus.idle => _copy(status: TimerStatus.running, endsAtUtc: nowUtc.add(duration)),
    TimerStatus.paused => _copy(status: TimerStatus.running, endsAtUtc: nowUtc.add(remaining ?? duration)),
    _ => this,
  };

  CountdownTimer pause(DateTime nowUtc) => status == TimerStatus.running
      ? _copy(status: TimerStatus.paused, remaining: endsAtUtc!.difference(nowUtc))
      : this;

  CountdownTimer reset() => _copy(status: TimerStatus.idle);

  CountdownTimer ring() => _copy(status: TimerStatus.ringing);

  /// „+1:00“. Ein klingelnder Timer läuft danach wieder eine Minute.
  CountdownTimer addMinute(DateTime nowUtc) {
    const minute = Duration(minutes: 1);
    final newDuration = _clamp(duration + minute);
    return switch (status) {
      TimerStatus.idle => _copy(duration: newDuration),
      TimerStatus.paused => _copy(duration: newDuration, remaining: (remaining ?? duration) + minute),
      TimerStatus.running => _copy(duration: newDuration, endsAtUtc: endsAtUtc!.add(minute)),
      TimerStatus.ringing => _copy(status: TimerStatus.running, endsAtUtc: nowUtc.add(minute)),
    };
  }

  CountdownTimer withLabel(String label) => _copy(label: label);

  static Duration _clamp(Duration d) => d > maxDuration ? maxDuration : d;

  CountdownTimer _copy({
    String? label,
    Duration? duration,
    TimerStatus? status,
    DateTime? endsAtUtc,
    Duration? remaining,
  }) {
    final s = status ?? this.status;
    return CountdownTimer(
      id: id,
      label: label ?? this.label,
      duration: duration ?? this.duration,
      status: s,
      endsAtUtc: (s == TimerStatus.running || s == TimerStatus.ringing) ? (endsAtUtc ?? this.endsAtUtc) : null,
      remaining: s == TimerStatus.paused ? (remaining ?? this.remaining) : null,
      soundId: soundId,
      sortOrder: sortOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CountdownTimer &&
      other.id == id &&
      other.label == label &&
      other.duration == duration &&
      other.status == status &&
      other.endsAtUtc == endsAtUtc &&
      other.remaining == remaining &&
      other.soundId == soundId &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(id, label, duration, status, endsAtUtc, remaining, soundId, sortOrder);
}

/// Eine gespeicherte Timer-Vorlage.
class TimerPreset {
  const TimerPreset({required this.id, required this.label, required this.duration});

  final int id;
  final String label;
  final Duration duration;
}
