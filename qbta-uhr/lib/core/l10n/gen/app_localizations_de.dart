// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'QBTA Uhr';

  @override
  String get tabAlarm => 'Wecker';

  @override
  String get tabClock => 'Uhr';

  @override
  String get tabTimer => 'Timer';

  @override
  String get tabStopwatch => 'Stoppuhr';

  @override
  String get stopwatch => 'Stoppuhr';

  @override
  String get addAlarm => 'Wecker hinzufügen';

  @override
  String get addCity => 'Stadt hinzufügen';

  @override
  String get addLabel => 'Label hinzufügen';

  @override
  String get addTimer => 'Timer hinzufügen';

  @override
  String timerAutoLabel(String duration) {
    return '$duration-Timer';
  }

  @override
  String get alarmDeleted => 'Wecker gelöscht';

  @override
  String alarmSetFor(String duration) {
    return 'Wecker klingelt in $duration';
  }

  @override
  String nextAlarmIn(String duration) {
    return 'Nächster Wecker in $duration';
  }

  @override
  String get noActiveAlarms => 'Keine aktiven Wecker';

  @override
  String get noAlarms => 'Keine Wecker';

  @override
  String durationDaysHours(int days, int hours) {
    return '$days T. $hours Std.';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String minutesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Minuten', one: '1 Minute');
    return '$_temp0';
  }

  @override
  String secondsN(int count) {
    return '$count Sekunden';
  }

  @override
  String hoursOffset(String value) {
    return '$value Std.';
  }

  @override
  String get sameTime => 'Gleiche Zeit';

  @override
  String get today => 'Heute';

  @override
  String get tomorrow => 'Morgen';

  @override
  String get yesterday => 'Gestern';

  @override
  String get everyDay => 'Täglich';

  @override
  String get workdays => 'Werktags';

  @override
  String get weekends => 'Am Wochenende';

  @override
  String get notScheduled => 'Nicht geplant';

  @override
  String snoozedUntil(String time) {
    return 'Geschlummert bis $time';
  }

  @override
  String get nextSkipped => 'Nächster übersprungen';

  @override
  String get skipNext => 'Nächsten überspringen';

  @override
  String get undoSkip => 'Überspringen aufheben';

  @override
  String get changeTime => 'Uhrzeit ändern';

  @override
  String get collapse => 'Einklappen';

  @override
  String get expand => 'Aufklappen';

  @override
  String get pickDate => 'Datum wählen';

  @override
  String get clearDate => 'Datum entfernen';

  @override
  String get label => 'Label';

  @override
  String get sound => 'Ton';

  @override
  String get soundCustom => 'Eigene Datei …';

  @override
  String get soundSilent => 'Lautlos';

  @override
  String get soundMorgenrot => 'Morgenrot';

  @override
  String get soundLichtung => 'Lichtung';

  @override
  String get soundGlockenspiel => 'Glockenspiel';

  @override
  String get soundPuls => 'Puls';

  @override
  String get soundKuechenuhr => 'Küchenuhr';

  @override
  String get soundTiefsee => 'Tiefsee';

  @override
  String get vibrate => 'Vibration';

  @override
  String get gradualVolume => 'Ansteigende Lautstärke';

  @override
  String get snoozeLength => 'Schlummerdauer';

  @override
  String get delete => 'Löschen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get cityRemoved => 'Stadt entfernt';

  @override
  String get removeCity => 'Entfernen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Fertig';

  @override
  String get open => 'Öffnen';

  @override
  String get off => 'Aus';

  @override
  String get never => 'Nie';

  @override
  String get clear => 'Leeren';

  @override
  String get snooze => 'Schlummern';

  @override
  String get dismiss => 'Beenden';

  @override
  String get stop => 'Stopp';

  @override
  String get start => 'Starten';

  @override
  String get pause => 'Pausieren';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get lap => 'Runde';

  @override
  String lapN(int n) {
    return 'Runde $n';
  }

  @override
  String get fastest => 'Schnellste';

  @override
  String get slowest => 'Langsamste';

  @override
  String get copyToClipboard => 'In Zwischenablage kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get plusOneMinute => '+1:00';

  @override
  String get unitH => 'h';

  @override
  String get unitM => 'm';

  @override
  String get unitS => 's';

  @override
  String get saveAsPreset => 'Als Vorlage speichern';

  @override
  String get presetName => 'Name der Vorlage';

  @override
  String get timerExpired => 'Timer abgelaufen';

  @override
  String get upcomingAlarm => 'Bevorstehender Wecker';

  @override
  String get dismissNow => 'Jetzt beenden';

  @override
  String get missedAlarm => 'Verpasster Wecker';

  @override
  String get searchCity => 'Stadt oder Land suchen';

  @override
  String get noCitiesFound => 'Keine Stadt gefunden';

  @override
  String get homeTime => 'Heimat';

  @override
  String get nightMode => 'Nachtmodus';

  @override
  String get settings => 'Einstellungen';

  @override
  String get moreOptions => 'Weitere Optionen';

  @override
  String get privacy => 'Datenschutz';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get version => 'Version';

  @override
  String get trayOpen => 'QBTA Uhr öffnen';

  @override
  String get trayQuit => 'Beenden';

  @override
  String get windowMinimize => 'Minimieren';

  @override
  String get windowMaximize => 'Maximieren';

  @override
  String get windowClose => 'Schließen';

  @override
  String get channelAlarm => 'Klingelnde Wecker';

  @override
  String get channelUpcoming => 'Bevorstehende Wecker';

  @override
  String get channelMissed => 'Verpasste Wecker';

  @override
  String get channelTimerRunning => 'Laufende Timer';

  @override
  String get channelTimerDone => 'Abgelaufene Timer';

  @override
  String get channelStopwatch => 'Stoppuhr';

  @override
  String get sectionAppearance => 'Darstellung';

  @override
  String get sectionDesktop => 'Desktop';

  @override
  String get sectionData => 'Daten';

  @override
  String get sectionAbout => 'Info';

  @override
  String get theme => 'Design';

  @override
  String get themeSystem => 'Wie System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get colorScheme => 'Farbschema';

  @override
  String get colorSchemeHint =>
      '„QBTA“ sieht auf allen Geräten gleich aus. „Systemfarben“ übernimmt die Farben deines Hintergrundbilds (Android 12+).';

  @override
  String get schemeDefault => 'QBTA (Standard)';

  @override
  String get schemeDynamic => 'Systemfarben';

  @override
  String get schemeBlue => 'Blau';

  @override
  String get schemeTeal => 'Petrol';

  @override
  String get schemeGreen => 'Grün';

  @override
  String get schemeAmber => 'Bernstein';

  @override
  String get schemeOrange => 'Orange';

  @override
  String get schemeRed => 'Rot';

  @override
  String get schemePink => 'Pink';

  @override
  String get schemePurple => 'Lila';

  @override
  String get clockStyle => 'Uhrstil';

  @override
  String get digital => 'Digital';

  @override
  String get analog => 'Analog';

  @override
  String get showSeconds => 'Sekunden anzeigen';

  @override
  String get hourFormat => '24-Stunden-Format';

  @override
  String get automatic => 'Automatisch';

  @override
  String get hour24 => '24 Stunden';

  @override
  String get hour12 => '12 Stunden';

  @override
  String get startScreen => 'Startbildschirm';

  @override
  String get homeTimeZone => 'Heimatzeitzone';

  @override
  String get systemDefault => 'Wie System';

  @override
  String get autoHomeClock => 'Heimatzeit automatisch anzeigen';

  @override
  String get autoHomeClockBody => 'Auf Reisen zusätzlich die Uhrzeit zu Hause anzeigen';

  @override
  String get silenceAfter => 'Automatisch verstummen nach';

  @override
  String get alarmVolume => 'Lautstärke';

  @override
  String get volumeButtons => 'Lautstärketasten';

  @override
  String get volumeButtonsVolume => 'Lautstärke ändern';

  @override
  String get firstWeekday => 'Woche beginnt am';

  @override
  String get languageDefault => 'Gemäß Sprache';

  @override
  String get upcomingNotice => 'Hinweis auf bevorstehende Wecker';

  @override
  String get upcomingNoticeBody => '2 Stunden vorher, mit „Jetzt beenden“';

  @override
  String get permissionsTitle => 'Berechtigungen für Wecker';

  @override
  String get permissionsCheck => 'Prüfen, ob Wecker zuverlässig klingeln können';

  @override
  String get permissionsIntro =>
      'Damit Wecker zuverlässig klingeln, braucht die App diese Berechtigungen. Es werden keine Daten erhoben oder versendet.';

  @override
  String get permNotifications => 'Benachrichtigungen';

  @override
  String get permNotificationsBody => 'Für Wecker, Timer und Stoppuhr';

  @override
  String get permExactAlarms => 'Wecker und Erinnerungen';

  @override
  String get permExactAlarmsBody => 'Damit Wecker auf die Sekunde genau klingeln';

  @override
  String get permFullScreen => 'Vollbild-Benachrichtigungen';

  @override
  String get permFullScreenBody => 'Weckbildschirm auch bei gesperrtem Gerät';

  @override
  String get permBattery => 'Akkuoptimierung';

  @override
  String get permBatteryBody => 'Akkuoptimierung für diese App deaktivieren';

  @override
  String permBatteryVendorBody(String vendor) {
    return 'Geräte von $vendor beenden Apps oft im Hintergrund. Bitte Akkuoptimierung deaktivieren und Autostart erlauben.';
  }

  @override
  String get timerSound => 'Timerton';

  @override
  String get launchAtStartup => 'Mit System starten';

  @override
  String get launchAtStartupBody => 'Wecker klingeln nur, solange die App läuft (auch im Tray)';

  @override
  String get closeToTray => 'Beim Schließen in den Tray';

  @override
  String get closeToTrayBody => 'Die App läuft im Hintergrund weiter';

  @override
  String get missedCatchUp => 'Verpasste Wecker nachholen bis';

  @override
  String get desktopLimitTitle => 'Hinweis zum Standby';

  @override
  String get desktopLimitBody =>
      'Im Standby kann ein PC nicht klingeln. Verpasste Wecker werden nach dem Aufwachen nachgeholt oder gemeldet.';

  @override
  String get exportData => 'Daten exportieren';

  @override
  String get exportDataBody => 'Wecker, Weltuhr, Vorlagen und Einstellungen als JSON-Datei';

  @override
  String get exportDone => 'Export gespeichert';

  @override
  String get importData => 'Daten importieren';

  @override
  String get importModeQuestion => 'Vorhandene Daten ersetzen oder ergänzen?';

  @override
  String get importMerge => 'Ergänzen';

  @override
  String get importReplace => 'Ersetzen';

  @override
  String get importDone => 'Import abgeschlossen';

  @override
  String importFailed(String reason) {
    return 'Import fehlgeschlagen: $reason';
  }

  @override
  String get wipeData => 'Alle Daten löschen';

  @override
  String get wipeDataBody => 'Wecker, Timer, Weltuhr und Einstellungen';

  @override
  String get wipeConfirm => 'Alle Daten dieser App werden unwiderruflich gelöscht.';

  @override
  String get wipeDone => 'Alle Daten gelöscht';

  @override
  String get privacyIntro => 'Diese App erhebt keine Daten. Sie funktioniert vollständig ohne Internet.';

  @override
  String get privacyNoNetworkTitle => 'Kein Netzwerk';

  @override
  String get privacyNoNetworkBody =>
      'Die App baut keine Netzwerkverbindungen auf. Unter Android fehlt ihr sogar die Berechtigung dafür, im Flatpak (Linux) wird kein Netzwerkzugriff gewährt. Unter Windows stellt das der öffentlich prüfbare Code sicher. Zeitzonen und Städte sind in der App enthalten.';

  @override
  String get privacyNoTrackingTitle => 'Keine Analyse, keine Werbung';

  @override
  String get privacyNoTrackingBody =>
      'Keine Statistiken, keine Absturzberichte, keine Werbe-IDs, keine Konten, keine Google-Dienste.';

  @override
  String get privacyStorageTitle => 'Was gespeichert wird';

  @override
  String get privacyStorageBody =>
      'Nur deine Wecker, Timer, Weltuhr-Städte, Stoppuhr-Runden und Einstellungen – ausschließlich im privaten Speicher der App auf diesem Gerät. Unter Android ist die Cloud-Sicherung deaktiviert.';

  @override
  String get privacyPermissionsTitle => 'Berechtigungen';

  @override
  String get privacyPermissionsBody =>
      'Benachrichtigungen, exakte Wecker, Vollbild-Weckbildschirm, Vibration und Start nach dem Hochfahren – nur damit Wecker zuverlässig klingeln. Kein Standort, keine Kontakte, kein Speicherzugriff.';

  @override
  String get privacyControlTitle => 'Deine Kontrolle';

  @override
  String get privacyControlBody => 'Unter Einstellungen › Daten kannst du alles exportieren oder vollständig löschen.';

  @override
  String get privacySourceTitle => 'Offener Quellcode';

  @override
  String get privacySourceBody => 'Der Quellcode ist öffentlich und kann geprüft werden.';
}
