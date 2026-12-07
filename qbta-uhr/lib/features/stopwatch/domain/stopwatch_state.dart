enum StopwatchStatus { idle, running, paused }

class Lap {
  const Lap({required this.index, required this.lapTime, required this.totalTime});

  /// 1-basiert.
  final int index;
  final Duration lapTime;
  final Duration totalTime;

  @override
  bool operator ==(Object other) =>
      other is Lap && other.index == index && other.lapTime == lapTime && other.totalTime == totalTime;

  @override
  int get hashCode => Object.hash(index, lapTime, totalTime);
}

/// Zustand der Stoppuhr. Unveränderlich.
class StopwatchState {
  const StopwatchState({
    this.status = StopwatchStatus.idle,
    this.startedAtUtc,
    this.accumulated = Duration.zero,
    this.laps = const [],
  });

  static const int maxLaps = 999;

  final StopwatchStatus status;

  /// Beginn des aktuellen Laufabschnitts (nur bei [StopwatchStatus.running]).
  final DateTime? startedAtUtc;

  /// Summe aller abgeschlossenen Laufabschnitte.
  final Duration accumulated;

  /// Neueste Runde zuerst.
  final List<Lap> laps;

  Duration elapsedAt(DateTime nowUtc) {
    if (status != StopwatchStatus.running) return accumulated;
    final running = nowUtc.difference(startedAtUtc!);
    return accumulated + (running.isNegative ? Duration.zero : running);
  }

  /// Zeit seit der letzten Runde.
  Duration currentLapAt(DateTime nowUtc) {
    final total = elapsedAt(nowUtc);
    return laps.isEmpty ? total : total - laps.first.totalTime;
  }

  StopwatchState start(DateTime nowUtc) => status == StopwatchStatus.running
      ? this
      : StopwatchState(status: StopwatchStatus.running, startedAtUtc: nowUtc, accumulated: accumulated, laps: laps);

  StopwatchState pause(DateTime nowUtc) => status != StopwatchStatus.running
      ? this
      : StopwatchState(status: StopwatchStatus.paused, accumulated: elapsedAt(nowUtc), laps: laps);

  StopwatchState lap(DateTime nowUtc) {
    if (status != StopwatchStatus.running || laps.length >= maxLaps) return this;
    final total = elapsedAt(nowUtc);
    final lap = Lap(index: laps.length + 1, lapTime: currentLapAt(nowUtc), totalTime: total);
    return StopwatchState(status: status, startedAtUtc: startedAtUtc, accumulated: accumulated, laps: [lap, ...laps]);
  }

  StopwatchState reset() => const StopwatchState();

  /// Index der schnellsten/langsamsten Runde (erst ab zwei Runden sinnvoll).
  ({int fastest, int slowest})? get extremes {
    if (laps.length < 2) return null;
    var fastest = laps.first;
    var slowest = laps.first;
    for (final l in laps) {
      if (l.lapTime < fastest.lapTime) fastest = l;
      if (l.lapTime > slowest.lapTime) slowest = l;
    }
    return (fastest: fastest.index, slowest: slowest.index);
  }
}
