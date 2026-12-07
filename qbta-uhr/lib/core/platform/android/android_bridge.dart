import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../platform_bridge.dart';

/// Status der für Wecker relevanten Android-Berechtigungen.
class AndroidPermissionStatus {
  const AndroidPermissionStatus({
    required this.notifications,
    required this.exactAlarms,
    required this.fullScreenIntent,
    required this.ignoringBatteryOptimizations,
    required this.manufacturer,
  });

  factory AndroidPermissionStatus.fromMap(Map<Object?, Object?> m) => AndroidPermissionStatus(
    notifications: m['notifications'] as bool? ?? true,
    exactAlarms: m['exactAlarms'] as bool? ?? true,
    fullScreenIntent: m['fullScreenIntent'] as bool? ?? true,
    ignoringBatteryOptimizations: m['ignoringBatteryOptimizations'] as bool? ?? true,
    manufacturer: (m['manufacturer'] as String? ?? '').toLowerCase(),
  );

  final bool notifications;
  final bool exactAlarms;
  final bool fullScreenIntent;
  final bool ignoringBatteryOptimizations;
  final String manufacturer;

  bool get allGranted => notifications && exactAlarms && fullScreenIntent;

  /// Hersteller mit bekannt aggressiver Akkuoptimierung.
  bool get aggressiveVendor => const {
    'xiaomi',
    'redmi',
    'poco',
    'huawei',
    'honor',
    'samsung',
    'oneplus',
    'oppo',
    'realme',
    'vivo',
    'meizu',
    'asus',
    'wiko',
    'nokia',
    'tecno',
    'infinix',
  }.contains(manufacturer);
}

/// Plattformanbindung Android (Gegenstück: `QbtaPlatform.kt`).
///
/// Android plant und klingelt nativ (AlarmManager, Foreground Service), damit
/// Wecker auch ohne laufende Flutter-Engine zuverlässig sind. Ereignisse wie
/// „Schlummern“ landen in einer nativen Warteschlange und werden hier
/// abgeholt – sofort, wenn die App läuft, sonst beim nächsten Start bzw. von
/// der Hintergrund-Engine.
class AndroidBridge implements PlatformBridge {
  AndroidBridge() {
    _channel.setMethodCallHandler(_onCall);
  }

  static const MethodChannel _channel = MethodChannel('de.qbta.uhr/platform');

  final _events = StreamController<PlatformEvent>.broadcast();
  final _systemChanges = StreamController<void>.broadcast();
  final _ringing = ValueNotifier<List<ScheduleItem>>(const []);

  Future<Object?> _onCall(MethodCall call) async {
    switch (call.method) {
      case 'eventsAvailable':
        for (final e in await takePendingEvents()) {
          _events.add(e);
        }
      case 'systemChanged':
        _systemChanges.add(null);
    }
    return null;
  }

  @override
  Stream<PlatformEvent> get events => _events.stream;

  @override
  Stream<void> get systemChanges => _systemChanges.stream;

  @override
  ValueListenable<List<ScheduleItem>> get ringing => _ringing;

  @override
  Future<List<PlatformEvent>> takePendingEvents() async {
    final list = await _channel.invokeListMethod<Map<Object?, Object?>>('takePendingEvents') ?? const [];
    return [for (final m in list) ?_tryParse(m)];
  }

  static PlatformEvent? _tryParse(Map<Object?, Object?> m) {
    try {
      return PlatformEvent.fromMap(m);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> applySchedule(List<ScheduleItem> items) =>
      _channel.invokeMethod('applySchedule', [for (final i in items) i.toMap()]);

  @override
  Future<void> updateOngoing(OngoingState state) => _channel.invokeMethod('updateOngoing', state.toMap());

  @override
  Future<void> setStrings(NativeStrings strings) => _channel.invokeMethod('setStrings', strings.values);

  @override
  Future<void> dismiss(RingKey key) => _channel.invokeMethod('dismiss', {'kind': key.kind.name, 'id': key.id});

  @override
  Future<void> snooze(RingKey key) => _channel.invokeMethod('snooze', {'kind': key.kind.name, 'id': key.id});

  @override
  Future<void> addMinute(RingKey key) => _channel.invokeMethod('addMinute', {'kind': key.kind.name, 'id': key.id});

  @override
  Future<void> preview(String? soundId) => _channel.invokeMethod('preview', {'soundId': soundId});

  // ------------------------------------------------- Android-spezifisch

  static Future<AndroidPermissionStatus> permissionStatus() async =>
      AndroidPermissionStatus.fromMap(await _channel.invokeMapMethod<Object?, Object?>('permissionStatus') ?? const {});

  static Future<void> requestNotificationPermission() => _channel.invokeMethod('requestNotificationPermission');

  static Future<void> openSettings(String which) => _channel.invokeMethod('openSettings', {'which': which});

  /// ARGB der System-Akzentfarbe (Android 12+), sonst `null`.
  static Future<int?> systemAccentColor() => _channel.invokeMethod<int>('systemAccentColor');

  static Future<void> setKeepScreenOn(bool on) => _channel.invokeMethod('setKeepScreenOn', {'on': on});

  /// Für den Weckbildschirm: aktuell klingelndes Element.
  static Future<ScheduleItem?> currentRinging() async {
    final m = await _channel.invokeMapMethod<Object?, Object?>('currentRinging');
    return m == null ? null : ScheduleItem.fromMap(m);
  }

  /// Meldet dem Hintergrunddienst, dass die Hintergrund-Engine fertig ist.
  static Future<void> backgroundDone() => _channel.invokeMethod('backgroundDone');
}
