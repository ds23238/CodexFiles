import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../time/clock.dart';
import '../platform_bridge.dart';
import 'desktop_notifications.dart';
import 'sound_player.dart';

/// Plattformanbindung für Linux und Windows.
///
/// Es gibt dort keinen systemweiten Weckdienst. Wecker klingeln, solange die
/// App läuft – sichtbar oder nur im Tray (docs/PLAN.md, Abschnitt 10).
///
/// Die Planung verwendet einen einzigen Dart-Timer auf den nächsten
/// Zeitpunkt, höchstens jedoch [checkInterval]. Bei jedem Durchlauf wird mit
/// der Wanduhr verglichen. Dadurch werden Uhrumstellungen und Standby
/// automatisch erkannt: Nach dem Aufwachen sind fällige Zeitpunkte
/// überschritten und werden nachgeholt oder als verpasst gemeldet.
class DesktopBridge implements PlatformBridge {
  DesktopBridge({
    required this.clock,
    required this.catchUp,
    this.onRing,
    this.onTooltip,
    SoundPlayer? player,
    this.notificationsEnabled = true,
  }) : _player = player ?? SoundPlayer();

  static const Duration checkInterval = Duration(seconds: 5);

  final Clock clock;

  /// Bis zu dieser Verspätung wird ein Wecker nachgeholt, danach als
  /// verpasst gemeldet.
  final Duration Function() catchUp;

  /// Fenster in den Vordergrund holen.
  final Future<void> Function()? onRing;

  /// Tray-Tooltip aktualisieren.
  final void Function(OngoingState state)? onTooltip;

  final bool notificationsEnabled;
  final SoundPlayer _player;

  final _events = StreamController<PlatformEvent>.broadcast();
  final _ringing = ValueNotifier<List<ScheduleItem>>(const []);
  final _systemChanges = StreamController<void>.broadcast();
  final Set<String> _handled = {};
  final Map<RingKey, Timer> _silenceTimers = {};
  final Map<RingKey, DesktopNotificationHandle?> _notifications = {};

  List<ScheduleItem> _items = const [];
  Map<String, String> _strings = const {};
  Timer? _timer;
  DateTime? _lastWall;
  Duration? _lastMono;

  @override
  Stream<PlatformEvent> get events => _events.stream;

  @override
  ValueListenable<List<ScheduleItem>> get ringing => _ringing;

  /// Meldet erkannte Sprünge der Systemzeit (z. B. nach Standby).
  @override
  Stream<void> get systemChanges => _systemChanges.stream;

  @visibleForTesting
  List<ScheduleItem> get scheduled => _items;

  @override
  Future<List<PlatformEvent>> takePendingEvents() async => const [];

  @override
  Future<void> applySchedule(List<ScheduleItem> items) async {
    _items = List.unmodifiable(items);
    final current = {for (final i in _items) _id(i)};
    _handled.removeWhere((id) => !current.contains(id));
    _check();
  }

  @override
  Future<void> updateOngoing(OngoingState state) async => onTooltip?.call(state);

  @override
  Future<void> setStrings(NativeStrings strings) async => _strings = strings.values;

  String _s(String key, [String fallback = '']) => _strings[key] ?? fallback;

  // ------------------------------------------------------------- Planung

  void _arm() {
    _timer?.cancel();
    final now = clock.nowUtc();
    var delay = checkInterval;
    for (final item in _items) {
      if (_handled.contains(_id(item))) continue;
      final d = item.triggerAtUtc.difference(now);
      if (d < delay) delay = d;
    }
    _timer = Timer(delay.isNegative ? Duration.zero : delay, _check);
  }

  /// Prüft fällige Zeitpunkte. Öffentlich für Tests.
  @visibleForTesting
  void check() => _check();

  void _check() {
    final now = clock.nowUtc();
    final mono = clock.monotonic();
    if (_lastWall != null && _lastMono != null) {
      final expected = _lastWall!.add(mono - _lastMono!);
      if ((now.difference(expected)).abs() > const Duration(seconds: 2)) {
        _systemChanges.add(null);
      }
    }
    _lastWall = now;
    _lastMono = mono;

    final due = [
      for (final item in _items)
        if (!item.triggerAtUtc.isAfter(now) && !_handled.contains(_id(item))) item,
    ];
    // Pro Schlüssel nur das späteste fällige Auftreten behandeln.
    final latest = <String, ScheduleItem>{};
    for (final item in due) {
      _handled.add(_id(item));
      final k = '${item.key}:${item.isUpcomingNotice}';
      final prev = latest[k];
      if (prev == null || item.triggerAtUtc.isAfter(prev.triggerAtUtc)) latest[k] = item;
    }
    for (final item in latest.values) {
      _fire(item, now);
    }
    _arm();
  }

  void _fire(ScheduleItem item, DateTime now) {
    final lateness = now.difference(item.triggerAtUtc);
    if (item.isUpcomingNotice) {
      unawaited(_showUpcoming(item));
      return;
    }
    if (item.key.kind == RingKind.alarm && _ringingItem(item.key) != null) return;
    final isAlarm = item.key.kind == RingKind.alarm;
    if (lateness <= catchUp()) {
      _events.add(
        PlatformEvent(
          isAlarm ? PlatformEventType.alarmFired : PlatformEventType.timerFired,
          id: item.key.id,
          atUtc: item.triggerAtUtc,
        ),
      );
      unawaited(_ring(item));
    } else {
      _events.add(
        PlatformEvent(
          isAlarm ? PlatformEventType.alarmMissed : PlatformEventType.timerReset,
          id: item.key.id,
          atUtc: item.triggerAtUtc,
        ),
      );
      unawaited(
        _notify(
          RingKey(item.key.kind, -item.key.id - 1),
          isAlarm ? _s('missedAlarm', 'Missed alarm') : _s('timerExpired', 'Timer expired'),
          '${item.title} · ${_s('at', '')} ${_hhmm(item.triggerAtUtc)}'.trim(),
        ),
      );
    }
  }

  static String _id(ScheduleItem i) => '${i.key}:${i.isUpcomingNotice}:${i.triggerAtUtc.millisecondsSinceEpoch}';

  static String _hhmm(DateTime utc) {
    final l = utc.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  }

  // ------------------------------------------------------------- Klingeln

  Future<void> _ring(ScheduleItem item) async {
    _ringing.value = [
      for (final r in _ringing.value)
        if (r.key != item.key) r,
      item,
    ];
    _silenceTimers[item.key]?.cancel();
    if (item.silenceAfterMinutes > 0) {
      _silenceTimers[item.key] = Timer(Duration(minutes: item.silenceAfterMinutes), () => dismiss(item.key));
    }
    await _player.play(
      item.soundId,
      volume: item.volume,
      gradual: Duration(seconds: item.gradualVolumeSeconds),
    );
    await onRing?.call();
    final isAlarm = item.key.kind == RingKind.alarm;
    await _notify(
      item.key,
      item.title,
      isAlarm ? _hhmm(item.triggerAtUtc) : _s('timerExpired', 'Timer expired'),
      actions: [if (isAlarm) _s('snooze', 'Snooze') else _s('addMinute', '+1:00'), _s('dismiss', 'Dismiss')],
      onAction: (i) => i == 0 ? (isAlarm ? snooze(item.key) : addMinute(item.key)) : dismiss(item.key),
    );
  }

  Future<void> _stopRinging(RingKey key) async {
    _silenceTimers.remove(key)?.cancel();
    _ringing.value = [
      for (final r in _ringing.value)
        if (r.key != key) r,
    ];
    if (_ringing.value.isEmpty) {
      await _player.stop();
    } else {
      final next = _ringing.value.last;
      await _player.play(next.soundId, volume: next.volume);
    }
    final n = _notifications.remove(key);
    if (n != null && notificationsEnabled) await _safe(n.close);
  }

  ScheduleItem? _ringingItem(RingKey key) {
    for (final r in _ringing.value) {
      if (r.key == key) return r;
    }
    return null;
  }

  // Bei allen Aktionen wird das Ereignis zuerst gemeldet: Fehler beim
  // Aufräumen (z. B. fehlender Benachrichtigungsdienst) dürfen es nicht
  // verschlucken.

  @override
  Future<void> dismiss(RingKey key) async {
    final item = _ringingItem(key);
    if (item != null) {
      _events.add(
        PlatformEvent(
          key.kind == RingKind.alarm ? PlatformEventType.alarmDismissed : PlatformEventType.timerDismissed,
          id: key.id,
          atUtc: clock.nowUtc(),
        ),
      );
    }
    await _stopRinging(key);
  }

  @override
  Future<void> snooze(RingKey key) async {
    final item = _ringingItem(key);
    if (item != null && key.kind == RingKind.alarm) {
      final now = clock.nowUtc();
      _events.add(
        PlatformEvent(
          PlatformEventType.alarmSnoozed,
          id: key.id,
          atUtc: now,
          untilUtc: now.add(Duration(minutes: math.max(1, item.snoozeMinutes))),
        ),
      );
    }
    await _stopRinging(key);
  }

  @override
  Future<void> addMinute(RingKey key) async {
    final item = _ringingItem(key);
    if (item != null && key.kind == RingKind.timer) {
      _events.add(PlatformEvent(PlatformEventType.timerAddMinute, id: key.id, atUtc: clock.nowUtc()));
    }
    await _stopRinging(key);
  }

  @override
  Future<void> preview(String? soundId) async {
    if (soundId == null) {
      if (_ringing.value.isEmpty) await _player.stop();
      return;
    }
    await _player.play(soundId, volume: 0.6, loop: false);
  }

  // ------------------------------------------------------ Benachrichtigungen

  Future<void> _showUpcoming(ScheduleItem item) async {
    final at = item.alarmTimeUtc;
    if (at == null || !at.isAfter(clock.nowUtc())) return;
    await _notify(
      RingKey(RingKind.alarm, -item.key.id - 1000000),
      _s('upcomingAlarm', 'Upcoming alarm'),
      '${item.title} · ${_hhmm(at)}',
      actions: [_s('dismissNow', 'Dismiss now')],
      onAction: (_) => _events.add(
        PlatformEvent(PlatformEventType.alarmSkipped, id: item.key.id, atUtc: clock.nowUtc(), untilUtc: at),
      ),
    );
  }

  Future<void> _notify(
    RingKey key,
    String title,
    String body, {
    List<String> actions = const [],
    void Function(int index)? onAction,
  }) async {
    if (!notificationsEnabled) return;
    final previous = _notifications.remove(key);
    if (previous != null) await _safe(previous.close);
    final n = await showDesktopNotification(
      title: title,
      body: body,
      actions: actions,
      onAction: onAction,
      onClick: () => unawaited(onRing?.call()),
    );
    _notifications[key] = n;
  }

  /// Benachrichtigungen sind auf dem Desktop optional (z. B. kein
  /// Benachrichtigungsdienst unter einem minimalen Fenstermanager).
  static Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('Desktop-Benachrichtigung nicht möglich: $e');
    }
  }

  Future<void> dispose() async {
    _timer?.cancel();
    for (final t in _silenceTimers.values) {
      t.cancel();
    }
    await _player.dispose();
    await _events.close();
    await _systemChanges.close();
  }
}
