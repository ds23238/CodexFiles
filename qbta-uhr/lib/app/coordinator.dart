import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/db/database.dart';
import '../core/platform/platform_bridge.dart';
import '../core/time/clock.dart';
import '../features/alarm/domain/alarm.dart';
import '../features/alarm/domain/next_occurrence.dart';
import '../features/settings/domain/app_settings.dart';
import '../features/stopwatch/domain/stopwatch_state.dart';
import '../features/timer/domain/countdown_timer.dart';

/// Texte, die der Koordinator für Planung und Benachrichtigungen benötigt.
class CoordinatorStrings {
  const CoordinatorStrings({required this.alarm, required this.timer, required this.stopwatch, this.timerAuto});

  final String alarm;
  final String timer;
  final String stopwatch;

  /// Automatisches Label eines Timers ohne eigenes Label („1h-Timer“).
  final String Function(Duration duration)? timerAuto;

  String timerTitle(String label, Duration duration) => label.isNotEmpty ? label : (timerAuto?.call(duration) ?? timer);
}

/// Bindeglied zwischen Datenbank (Quelle der Wahrheit) und Plattform.
///
/// * [reconcile] leitet aus der Datenbank vollständig ab, was die Plattform
///   planen soll, und übergibt es (docs/PLAN.md, Abschnitt 6).
/// * [handle] wendet Plattformereignisse (Klingeln, Schlummern, Aktionen aus
///   Benachrichtigungen) auf die Datenbank an.
class Coordinator {
  Coordinator({
    required this.db,
    required this.bridge,
    required this.wallClock,
    required this.sessionClock,
    required this.location,
    required this.strings,
    this.rescheduleRingingTimers = false,
  });

  /// Desktop: Klingelnde Timer, die die Plattform nicht (mehr) klingeln lässt
  /// – etwa nach einem Neustart der App –, werden erneut übergeben und dort
  /// nachgeholt bzw. als abgelaufen gemeldet. Android klingelt nativ weiter.
  final bool rescheduleRingingTimers;

  final AppDatabase db;
  final PlatformBridge bridge;

  /// Echte Wanduhr – für Wecker.
  final Clock wallClock;

  /// An die Monotonuhr gekoppelte Uhr – für Timer und Stoppuhr.
  final Clock sessionClock;
  final tz.Location Function() location;
  CoordinatorStrings strings;

  /// Wie weit Weckzeitpunkte im Voraus an die Plattform übergeben werden.
  static const Duration scheduleHorizon = Duration(days: 8);
  static const Duration upcomingNoticeLead = Duration(hours: 2);

  final _stopwatchChanges = StreamController<StopwatchState>.broadcast();
  StreamSubscription<PlatformEvent>? _eventSub;
  Future<void> _queue = Future.value();
  bool _foreground = true;

  /// Neuer Stoppuhrzustand nach Änderungen, die nicht aus der UI kamen.
  Stream<StopwatchState> get stopwatchChanges => _stopwatchChanges.stream;

  /// Verbindet Plattformereignisse und holt Liegengebliebenes ab.
  Future<void> start() async {
    _eventSub = bridge.events.listen((e) => unawaited(handle(e)));
    await processPending();
  }

  Future<void> dispose() async {
    await _eventSub?.cancel();
    await _stopwatchChanges.close();
  }

  Future<void> processPending() async {
    final pending = await bridge.takePendingEvents();
    for (final e in pending) {
      await handle(e, reconcileAfter: false);
    }
    await reconcile();
  }

  /// Vordergrundstatus der UI. Benachrichtigungen für laufende Timer und die
  /// Stoppuhr erscheinen nur, wenn die App nicht sichtbar ist.
  Future<void> setForeground(bool foreground) async {
    _foreground = foreground;
    await updateOngoing();
  }

  /// Serialisiert Änderungen, damit sich Ereignisse nicht überholen.
  Future<T> _serial<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, s) {
        completer.completeError(e, s);
      }
    });
    return completer.future;
  }

  // ------------------------------------------------------------- Planung

  Future<void> reconcile() => _serial(_reconcile);

  Future<void> _reconcile() async {
    final items = await buildSchedule();
    await bridge.applySchedule(items);
    await _updateOngoing();
  }

  /// Berechnet die vollständige Planungsliste (öffentlich für Tests).
  @visibleForTesting
  Future<List<ScheduleItem>> buildSchedule() async {
    final settings = await db.loadSettings();
    final now = wallClock.nowUtc();
    final loc = location();
    final items = <ScheduleItem>[];

    for (final alarm in await db.allAlarms()) {
      final times = NextOccurrence.upcoming(alarm, now, loc, horizon: scheduleHorizon);
      for (final t in times) {
        items.add(_alarmItem(alarm, t, settings));
      }
      if (settings.upcomingNotice && times.isNotEmpty && alarm.snoozedUntil == null) {
        final first = times.first;
        // Liegt der Hinweiszeitpunkt bereits in der Vergangenheit, zeigt die
        // Plattform den Hinweis sofort (einmalig je Weckzeit) an.
        items.add(
          ScheduleItem(
            key: RingKey(RingKind.alarm, alarm.id),
            triggerAtUtc: first.subtract(upcomingNoticeLead),
            title: alarm.label.isEmpty ? strings.alarm : alarm.label,
            isUpcomingNotice: true,
            alarmTimeUtc: first,
          ),
        );
      }
    }

    for (final timer in await db.allTimers()) {
      final orphanedRinging =
          rescheduleRingingTimers &&
          timer.status == TimerStatus.ringing &&
          !bridge.ringing.value.any((i) => i.key == RingKey(RingKind.timer, timer.id));
      if (timer.status != TimerStatus.running && !orphanedRinging) continue;
      items.add(
        ScheduleItem(
          key: RingKey(RingKind.timer, timer.id),
          triggerAtUtc: timer.endsAtUtc!,
          title: strings.timerTitle(timer.label, timer.duration),
          soundId: settings.timerSoundId,
          vibrate: settings.timerVibrate,
          gradualVolumeSeconds: settings.timerGradualVolumeSeconds,
          silenceAfterMinutes: settings.silenceAfterMinutes,
          volume: settings.alarmVolume,
        ),
      );
    }

    items.sort((a, b) => a.triggerAtUtc.compareTo(b.triggerAtUtc));
    return items;
  }

  ScheduleItem _alarmItem(Alarm alarm, DateTime t, AppSettings settings) => ScheduleItem(
    key: RingKey(RingKind.alarm, alarm.id),
    triggerAtUtc: t,
    title: alarm.label.isEmpty ? strings.alarm : alarm.label,
    soundId: alarm.soundId,
    vibrate: alarm.vibrate,
    gradualVolumeSeconds: alarm.gradualVolumeSeconds,
    silenceAfterMinutes: settings.silenceAfterMinutes,
    snoozeMinutes: alarm.snoozeMinutes ?? settings.snoozeMinutes,
    volume: settings.alarmVolume,
    volumeButtons: settings.volumeButtons.name,
  );

  Future<void> updateOngoing() => _serial(_updateOngoing);

  Future<void> _updateOngoing() async {
    if (_foreground) {
      await bridge.updateOngoing(const OngoingState());
      return;
    }
    final timers = [
      for (final t in await db.allTimers())
        if (t.status == TimerStatus.running || t.status == TimerStatus.paused)
          OngoingTimer(
            id: t.id,
            title: strings.timerTitle(t.label, t.duration),
            paused: t.status == TimerStatus.paused,
            endsAtUtc: t.endsAtUtc,
            remaining: t.remaining,
          ),
    ];
    final sw = await db.loadStopwatch();
    final stopwatch = sw.status == StopwatchStatus.idle
        ? null
        : OngoingStopwatch(
            title: strings.stopwatch,
            running: sw.status == StopwatchStatus.running,
            elapsed: sw.accumulated,
            startedAtUtc: sw.startedAtUtc,
            laps: sw.laps.length,
          );
    await bridge.updateOngoing(OngoingState(timers: timers, stopwatch: stopwatch));
  }

  // ------------------------------------------------------------ Ereignisse

  Future<void> handle(PlatformEvent e, {bool reconcileAfter = true}) => _serial(() async {
    await _apply(e);
    if (reconcileAfter) await _reconcile();
  });

  Future<void> _apply(PlatformEvent e) async {
    final now = sessionClock.nowUtc();
    switch (e.type) {
      case PlatformEventType.alarmFired:
      case PlatformEventType.alarmMissed:
        final alarm = await db.alarmById(e.id);
        if (alarm == null) return;
        final wasSnooze =
            alarm.snoozedUntil != null && !alarm.snoozedUntil!.isAfter(e.atUtc.add(const Duration(seconds: 1)));
        var updated = alarm.copyWith(snoozedUntil: () => null);
        if (!wasSnooze && !alarm.isRepeating) updated = updated.copyWith(enabled: false);
        if (alarm.skipUntil != null && !alarm.skipUntil!.isAfter(e.atUtc)) {
          updated = updated.copyWith(skipUntil: () => null);
        }
        await db.saveAlarm(updated);
      case PlatformEventType.alarmDismissed:
        final alarm = await db.alarmById(e.id);
        if (alarm == null) return;
        await db.saveAlarm(alarm.copyWith(snoozedUntil: () => null));
      case PlatformEventType.alarmSnoozed:
        final alarm = await db.alarmById(e.id);
        if (alarm == null || e.untilUtc == null) return;
        await db.saveAlarm(alarm.copyWith(snoozedUntil: () => e.untilUtc));
      case PlatformEventType.alarmSkipped:
        final alarm = await db.alarmById(e.id);
        if (alarm == null) return;
        if (alarm.snoozedUntil != null) {
          await db.saveAlarm(alarm.copyWith(snoozedUntil: () => null));
        } else if (alarm.isRepeating) {
          await db.saveAlarm(alarm.copyWith(skipUntil: () => e.untilUtc));
        } else {
          await db.saveAlarm(alarm.copyWith(enabled: false));
        }
      case PlatformEventType.timerFired:
        await _updateTimer(e.id, (t) => t.status == TimerStatus.running ? t.ring() : t);
      case PlatformEventType.timerDismissed:
      case PlatformEventType.timerReset:
        await _updateTimer(e.id, (t) => t.reset());
      case PlatformEventType.timerAddMinute:
        await _updateTimer(e.id, (t) => t.addMinute(now));
      case PlatformEventType.timerPause:
        await _updateTimer(e.id, (t) => t.pause(now));
      case PlatformEventType.timerResume:
        await _updateTimer(e.id, (t) => t.start(now));
      case PlatformEventType.stopwatchPause:
        await _updateStopwatch((s) => s.pause(now));
      case PlatformEventType.stopwatchResume:
        await _updateStopwatch((s) => s.start(now));
      case PlatformEventType.stopwatchLap:
        await _updateStopwatch((s) => s.lap(now));
      case PlatformEventType.stopwatchReset:
        await _updateStopwatch((s) => s.reset());
      case PlatformEventType.openTab:
        break;
    }
  }

  Future<void> _updateTimer(int id, CountdownTimer Function(CountdownTimer) f) async {
    final t = await db.timerById(id);
    if (t != null) await db.saveTimer(f(t));
  }

  Future<void> _updateStopwatch(StopwatchState Function(StopwatchState) f) async {
    final s = f(await db.loadStopwatch());
    await db.saveStopwatch(s);
    _stopwatchChanges.add(s);
  }

  // ----------------------------------------------------- UI-Operationen

  /// Wecker speichern (anlegen oder ändern) und neu planen.
  Future<int> saveAlarm(Alarm alarm) => _serial(() async {
    final id = await db.saveAlarm(alarm);
    await _reconcile();
    return id;
  });

  Future<void> deleteAlarm(int id) => _serial(() async {
    await db.deleteAlarm(id);
    await _reconcile();
  });

  Future<int> saveTimer(CountdownTimer timer) => _serial(() async {
    final id = await db.saveTimer(timer);
    await _reconcile();
    return id;
  });

  Future<void> deleteTimer(int id) => _serial(() async {
    await db.deleteTimer(id);
    await bridge.dismiss(RingKey(RingKind.timer, id));
    await _reconcile();
  });

  Future<void> saveStopwatch(StopwatchState s) => _serial(() async {
    await db.saveStopwatch(s);
    await _updateOngoing();
  });

  Future<void> saveSettings(AppSettings s) => _serial(() async {
    await db.saveSettings(s);
    await _reconcile();
  });
}
