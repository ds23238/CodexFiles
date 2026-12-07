enum AppThemeMode { system, light, dark }

enum ClockStyle { digital, analog }

enum ClockFormat { auto, h24, h12 }

enum VolumeButtonAction { volume, snooze, dismiss }

/// Farbschema. [qbta] ist der Standard und sieht auf allen Plattformen gleich
/// aus; [dynamic] übernimmt auf Android 12+ die Systemfarben (Material You).
enum ColorSchemeChoice { qbta, dynamic, blue, teal, green, amber, orange, red, pink, purple }

/// Alle Einstellungen der App. Unveränderlich, mit Standardwerten gemäß
/// docs/PLAN.md, Abschnitt 4.5.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.colorScheme = ColorSchemeChoice.qbta,
    this.clockStyle = ClockStyle.digital,
    this.showSeconds = false,
    this.hourFormat = ClockFormat.auto,
    this.homeTimeZone,
    this.autoHomeClock = true,
    this.startTab = 1,
    this.silenceAfterMinutes = 10,
    this.snoozeMinutes = 10,
    this.alarmVolume = 1.0,
    this.defaultGradualVolumeSeconds = 0,
    this.volumeButtons = VolumeButtonAction.volume,
    this.firstWeekday = 0,
    this.upcomingNotice = true,
    this.timerSoundId = 'builtin:kuechenuhr',
    this.timerGradualVolumeSeconds = 0,
    this.timerVibrate = true,
    this.launchAtStartup = true,
    this.closeToTray = true,
    this.missedCatchUpMinutes = 30,
    this.permissionsIntroShown = false,
  });

  factory AppSettings.fromMap(Map<String, Object?> m) {
    const d = AppSettings();
    T pick<T>(String key, T fallback) {
      final v = m[key];
      return v is T ? v : fallback;
    }

    E pickEnum<E extends Enum>(String key, List<E> values, E fallback) {
      final name = m[key];
      for (final v in values) {
        if (v.name == name) return v;
      }
      return fallback;
    }

    double pickDouble(String key, double fallback) {
      final v = m[key];
      return v is num ? v.toDouble() : fallback;
    }

    return AppSettings(
      themeMode: pickEnum('themeMode', AppThemeMode.values, d.themeMode),
      colorScheme: pickEnum('colorScheme', ColorSchemeChoice.values, d.colorScheme),
      clockStyle: pickEnum('clockStyle', ClockStyle.values, d.clockStyle),
      showSeconds: pick('showSeconds', d.showSeconds),
      hourFormat: pickEnum('hourFormat', ClockFormat.values, d.hourFormat),
      homeTimeZone: pick<String?>('homeTimeZone', d.homeTimeZone),
      autoHomeClock: pick('autoHomeClock', d.autoHomeClock),
      startTab: pick('startTab', d.startTab).clamp(0, 3),
      silenceAfterMinutes: pick('silenceAfterMinutes', d.silenceAfterMinutes),
      snoozeMinutes: pick('snoozeMinutes', d.snoozeMinutes).clamp(1, 30),
      alarmVolume: pickDouble('alarmVolume', d.alarmVolume).clamp(0.0, 1.0),
      defaultGradualVolumeSeconds: pick('defaultGradualVolumeSeconds', d.defaultGradualVolumeSeconds),
      volumeButtons: pickEnum('volumeButtons', VolumeButtonAction.values, d.volumeButtons),
      firstWeekday: pick('firstWeekday', d.firstWeekday).clamp(0, 7),
      upcomingNotice: pick('upcomingNotice', d.upcomingNotice),
      timerSoundId: pick('timerSoundId', d.timerSoundId),
      timerGradualVolumeSeconds: pick('timerGradualVolumeSeconds', d.timerGradualVolumeSeconds),
      timerVibrate: pick('timerVibrate', d.timerVibrate),
      launchAtStartup: pick('launchAtStartup', d.launchAtStartup),
      closeToTray: pick('closeToTray', d.closeToTray),
      missedCatchUpMinutes: pick('missedCatchUpMinutes', d.missedCatchUpMinutes),
      permissionsIntroShown: pick('permissionsIntroShown', d.permissionsIntroShown),
    );
  }

  /// Auswahlmöglichkeiten für „Automatisch verstummen“ (0 = nie).
  static const List<int> silenceOptions = [1, 5, 10, 15, 20, 25, 30, 0];

  /// Auswahlmöglichkeiten für ansteigende Lautstärke in Sekunden.
  static const List<int> gradualOptions = [0, 15, 30, 60, 300];

  final AppThemeMode themeMode;
  final ColorSchemeChoice colorScheme;
  final ClockStyle clockStyle;
  final bool showSeconds;
  final ClockFormat hourFormat;

  /// IANA-Zone der Heimat; `null` = Systemzone beim ersten Start.
  final String? homeTimeZone;

  /// Heimatuhr anzeigen, wenn die aktuelle Zone von der Heimatzone abweicht.
  final bool autoHomeClock;

  /// 0 = Wecker, 1 = Uhr, 2 = Timer, 3 = Stoppuhr.
  final int startTab;
  final int silenceAfterMinutes;
  final int snoozeMinutes;
  final double alarmVolume;
  final int defaultGradualVolumeSeconds;
  final VolumeButtonAction volumeButtons;

  /// 0 = gemäß Sprache, sonst [DateTime.monday] … [DateTime.sunday].
  final int firstWeekday;
  final bool upcomingNotice;
  final String timerSoundId;
  final int timerGradualVolumeSeconds;
  final bool timerVibrate;
  final bool launchAtStartup;
  final bool closeToTray;
  final int missedCatchUpMinutes;
  final bool permissionsIntroShown;

  Map<String, Object?> toMap() => {
    'themeMode': themeMode.name,
    'colorScheme': colorScheme.name,
    'clockStyle': clockStyle.name,
    'showSeconds': showSeconds,
    'hourFormat': hourFormat.name,
    'homeTimeZone': homeTimeZone,
    'autoHomeClock': autoHomeClock,
    'startTab': startTab,
    'silenceAfterMinutes': silenceAfterMinutes,
    'snoozeMinutes': snoozeMinutes,
    'alarmVolume': alarmVolume,
    'defaultGradualVolumeSeconds': defaultGradualVolumeSeconds,
    'volumeButtons': volumeButtons.name,
    'firstWeekday': firstWeekday,
    'upcomingNotice': upcomingNotice,
    'timerSoundId': timerSoundId,
    'timerGradualVolumeSeconds': timerGradualVolumeSeconds,
    'timerVibrate': timerVibrate,
    'launchAtStartup': launchAtStartup,
    'closeToTray': closeToTray,
    'missedCatchUpMinutes': missedCatchUpMinutes,
    'permissionsIntroShown': permissionsIntroShown,
  };

  /// Liefert eine Kopie, in der [key] durch [value] ersetzt ist.
  AppSettings withValue(String key, Object? value) => AppSettings.fromMap({...toMap(), key: value});
}
