// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'QBTA Uhr';

  @override
  String get tabAlarm => 'Alarm';

  @override
  String get tabClock => 'Clock';

  @override
  String get tabTimer => 'Timer';

  @override
  String get tabStopwatch => 'Stopwatch';

  @override
  String get stopwatch => 'Stopwatch';

  @override
  String get addAlarm => 'Add alarm';

  @override
  String get addCity => 'Add city';

  @override
  String get addLabel => 'Add label';

  @override
  String get addTimer => 'Add timer';

  @override
  String timerAutoLabel(String duration) {
    return '$duration timer';
  }

  @override
  String get alarmDeleted => 'Alarm deleted';

  @override
  String alarmSetFor(String duration) {
    return 'Alarm set for $duration from now';
  }

  @override
  String nextAlarmIn(String duration) {
    return 'Next alarm in $duration';
  }

  @override
  String get noActiveAlarms => 'No active alarms';

  @override
  String get noAlarms => 'No alarms';

  @override
  String durationDaysHours(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String minutesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minutes', one: '1 minute');
    return '$_temp0';
  }

  @override
  String secondsN(int count) {
    return '$count seconds';
  }

  @override
  String hoursOffset(String value) {
    return '$value h';
  }

  @override
  String get sameTime => 'Same time';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get everyDay => 'Every day';

  @override
  String get workdays => 'Weekdays';

  @override
  String get weekends => 'Weekends';

  @override
  String get notScheduled => 'Not scheduled';

  @override
  String snoozedUntil(String time) {
    return 'Snoozed until $time';
  }

  @override
  String get nextSkipped => 'Next skipped';

  @override
  String get skipNext => 'Skip next';

  @override
  String get undoSkip => 'Undo skip';

  @override
  String get changeTime => 'Change time';

  @override
  String get collapse => 'Collapse';

  @override
  String get expand => 'Expand';

  @override
  String get pickDate => 'Choose date';

  @override
  String get clearDate => 'Remove date';

  @override
  String get label => 'Label';

  @override
  String get sound => 'Sound';

  @override
  String get soundCustom => 'Own file …';

  @override
  String get soundSilent => 'Silent';

  @override
  String get soundMorgenrot => 'Daybreak';

  @override
  String get soundLichtung => 'Clearing';

  @override
  String get soundGlockenspiel => 'Glockenspiel';

  @override
  String get soundPuls => 'Pulse';

  @override
  String get soundKuechenuhr => 'Kitchen timer';

  @override
  String get soundTiefsee => 'Deep sea';

  @override
  String get vibrate => 'Vibrate';

  @override
  String get gradualVolume => 'Gradually increase volume';

  @override
  String get snoozeLength => 'Snooze length';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get cityRemoved => 'City removed';

  @override
  String get removeCity => 'Remove';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Done';

  @override
  String get open => 'Open';

  @override
  String get off => 'Off';

  @override
  String get never => 'Never';

  @override
  String get clear => 'Clear';

  @override
  String get snooze => 'Snooze';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get stop => 'Stop';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get reset => 'Reset';

  @override
  String get lap => 'Lap';

  @override
  String lapN(int n) {
    return 'Lap $n';
  }

  @override
  String get fastest => 'Fastest';

  @override
  String get slowest => 'Slowest';

  @override
  String get copyToClipboard => 'Copy to clipboard';

  @override
  String get copied => 'Copied';

  @override
  String get plusOneMinute => '+1:00';

  @override
  String get unitH => 'h';

  @override
  String get unitM => 'm';

  @override
  String get unitS => 's';

  @override
  String get saveAsPreset => 'Save as preset';

  @override
  String get presetName => 'Preset name';

  @override
  String get timerExpired => 'Time\'s up';

  @override
  String get upcomingAlarm => 'Upcoming alarm';

  @override
  String get dismissNow => 'Dismiss now';

  @override
  String get missedAlarm => 'Missed alarm';

  @override
  String get searchCity => 'Search for a city or country';

  @override
  String get noCitiesFound => 'No cities found';

  @override
  String get homeTime => 'Home';

  @override
  String get nightMode => 'Night mode';

  @override
  String get settings => 'Settings';

  @override
  String get moreOptions => 'More options';

  @override
  String get privacy => 'Privacy';

  @override
  String get licenses => 'Licences';

  @override
  String get version => 'Version';

  @override
  String get trayOpen => 'Open QBTA Uhr';

  @override
  String get trayQuit => 'Quit';

  @override
  String get windowMinimize => 'Minimise';

  @override
  String get windowMaximize => 'Maximise';

  @override
  String get windowClose => 'Close';

  @override
  String get channelAlarm => 'Ringing alarms';

  @override
  String get channelUpcoming => 'Upcoming alarms';

  @override
  String get channelMissed => 'Missed alarms';

  @override
  String get channelTimerRunning => 'Running timers';

  @override
  String get channelTimerDone => 'Expired timers';

  @override
  String get channelStopwatch => 'Stopwatch';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionDesktop => 'Desktop';

  @override
  String get sectionData => 'Data';

  @override
  String get sectionAbout => 'About';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get colorScheme => 'Colour scheme';

  @override
  String get colorSchemeHint =>
      '\"QBTA\" looks the same on all devices. \"System colours\" follows your wallpaper (Android 12+).';

  @override
  String get schemeDefault => 'QBTA (default)';

  @override
  String get schemeDynamic => 'System colours';

  @override
  String get schemeBlue => 'Blue';

  @override
  String get schemeTeal => 'Teal';

  @override
  String get schemeGreen => 'Green';

  @override
  String get schemeAmber => 'Amber';

  @override
  String get schemeOrange => 'Orange';

  @override
  String get schemeRed => 'Red';

  @override
  String get schemePink => 'Pink';

  @override
  String get schemePurple => 'Purple';

  @override
  String get clockStyle => 'Clock style';

  @override
  String get digital => 'Digital';

  @override
  String get analog => 'Analogue';

  @override
  String get showSeconds => 'Show seconds';

  @override
  String get hourFormat => '24-hour format';

  @override
  String get automatic => 'Automatic';

  @override
  String get hour24 => '24-hour';

  @override
  String get hour12 => '12-hour';

  @override
  String get startScreen => 'Start screen';

  @override
  String get homeTimeZone => 'Home time zone';

  @override
  String get systemDefault => 'System default';

  @override
  String get autoHomeClock => 'Automatic home clock';

  @override
  String get autoHomeClockBody => 'Show the time at home while travelling';

  @override
  String get silenceAfter => 'Silence after';

  @override
  String get alarmVolume => 'Volume';

  @override
  String get volumeButtons => 'Volume buttons';

  @override
  String get volumeButtonsVolume => 'Control volume';

  @override
  String get firstWeekday => 'Start week on';

  @override
  String get languageDefault => 'Language default';

  @override
  String get upcomingNotice => 'Upcoming alarm notification';

  @override
  String get upcomingNoticeBody => 'Two hours before, with \"Dismiss now\"';

  @override
  String get permissionsTitle => 'Alarm permissions';

  @override
  String get permissionsCheck => 'Check that alarms can ring reliably';

  @override
  String get permissionsIntro =>
      'For alarms to ring reliably, the app needs these permissions. No data is collected or sent.';

  @override
  String get permNotifications => 'Notifications';

  @override
  String get permNotificationsBody => 'For alarms, timers and the stopwatch';

  @override
  String get permExactAlarms => 'Alarms & reminders';

  @override
  String get permExactAlarmsBody => 'So alarms ring at exactly the right time';

  @override
  String get permFullScreen => 'Full-screen notifications';

  @override
  String get permFullScreenBody => 'Show the alarm screen on the lock screen';

  @override
  String get permBattery => 'Battery optimisation';

  @override
  String get permBatteryBody => 'Turn off battery optimisation for this app';

  @override
  String permBatteryVendorBody(String vendor) {
    return '$vendor devices often stop apps in the background. Please turn off battery optimisation and allow autostart.';
  }

  @override
  String get timerSound => 'Timer sound';

  @override
  String get launchAtStartup => 'Start with system';

  @override
  String get launchAtStartupBody => 'Alarms only ring while the app is running (also in the tray)';

  @override
  String get closeToTray => 'Close to tray';

  @override
  String get closeToTrayBody => 'Keep running in the background';

  @override
  String get missedCatchUp => 'Catch up missed alarms for';

  @override
  String get desktopLimitTitle => 'About sleep mode';

  @override
  String get desktopLimitBody =>
      'A computer cannot ring while asleep. Missed alarms ring or are reported after waking up.';

  @override
  String get exportData => 'Export data';

  @override
  String get exportDataBody => 'Alarms, world clock, presets and settings as JSON file';

  @override
  String get exportDone => 'Export saved';

  @override
  String get importData => 'Import data';

  @override
  String get importModeQuestion => 'Replace or add to existing data?';

  @override
  String get importMerge => 'Add';

  @override
  String get importReplace => 'Replace';

  @override
  String get importDone => 'Import finished';

  @override
  String importFailed(String reason) {
    return 'Import failed: $reason';
  }

  @override
  String get wipeData => 'Delete all data';

  @override
  String get wipeDataBody => 'Alarms, timers, world clock and settings';

  @override
  String get wipeConfirm => 'All data of this app will be deleted permanently.';

  @override
  String get wipeDone => 'All data deleted';

  @override
  String get privacyIntro => 'This app collects no data. It works entirely without the internet.';

  @override
  String get privacyNoNetworkTitle => 'No network';

  @override
  String get privacyNoNetworkBody =>
      'The app never connects to a network. On Android it does not even have the permission to do so, and the Linux Flatpak is not granted network access. On Windows this is ensured by the publicly auditable code. Time zones and cities are bundled with the app.';

  @override
  String get privacyNoTrackingTitle => 'No analytics, no ads';

  @override
  String get privacyNoTrackingBody =>
      'No statistics, no crash reports, no advertising IDs, no accounts, no Google services.';

  @override
  String get privacyStorageTitle => 'What is stored';

  @override
  String get privacyStorageBody =>
      'Only your alarms, timers, world clock cities, stopwatch laps and settings – exclusively in the app\'s private storage on this device. On Android, cloud backup is disabled.';

  @override
  String get privacyPermissionsTitle => 'Permissions';

  @override
  String get privacyPermissionsBody =>
      'Notifications, exact alarms, full-screen alarm screen, vibration and start after boot – only so that alarms ring reliably. No location, no contacts, no storage access.';

  @override
  String get privacyControlTitle => 'Your control';

  @override
  String get privacyControlBody => 'In Settings › Data you can export everything or delete it completely.';

  @override
  String get privacySourceTitle => 'Open source';

  @override
  String get privacySourceBody => 'The source code is public and can be audited.';
}
