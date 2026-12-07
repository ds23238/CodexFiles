import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de'), Locale('en')];

  /// No description provided for @appName.
  ///
  /// In de, this message translates to:
  /// **'QBTA Uhr'**
  String get appName;

  /// No description provided for @tabAlarm.
  ///
  /// In de, this message translates to:
  /// **'Wecker'**
  String get tabAlarm;

  /// No description provided for @tabClock.
  ///
  /// In de, this message translates to:
  /// **'Uhr'**
  String get tabClock;

  /// No description provided for @tabTimer.
  ///
  /// In de, this message translates to:
  /// **'Timer'**
  String get tabTimer;

  /// No description provided for @tabStopwatch.
  ///
  /// In de, this message translates to:
  /// **'Stoppuhr'**
  String get tabStopwatch;

  /// No description provided for @stopwatch.
  ///
  /// In de, this message translates to:
  /// **'Stoppuhr'**
  String get stopwatch;

  /// No description provided for @addAlarm.
  ///
  /// In de, this message translates to:
  /// **'Wecker hinzufügen'**
  String get addAlarm;

  /// No description provided for @addCity.
  ///
  /// In de, this message translates to:
  /// **'Stadt hinzufügen'**
  String get addCity;

  /// No description provided for @addLabel.
  ///
  /// In de, this message translates to:
  /// **'Label hinzufügen'**
  String get addLabel;

  /// No description provided for @addTimer.
  ///
  /// In de, this message translates to:
  /// **'Timer hinzufügen'**
  String get addTimer;

  /// No description provided for @timerAutoLabel.
  ///
  /// In de, this message translates to:
  /// **'{duration}-Timer'**
  String timerAutoLabel(String duration);

  /// No description provided for @alarmDeleted.
  ///
  /// In de, this message translates to:
  /// **'Wecker gelöscht'**
  String get alarmDeleted;

  /// No description provided for @alarmSetFor.
  ///
  /// In de, this message translates to:
  /// **'Wecker klingelt in {duration}'**
  String alarmSetFor(String duration);

  /// No description provided for @nextAlarmIn.
  ///
  /// In de, this message translates to:
  /// **'Nächster Wecker in {duration}'**
  String nextAlarmIn(String duration);

  /// No description provided for @noActiveAlarms.
  ///
  /// In de, this message translates to:
  /// **'Keine aktiven Wecker'**
  String get noActiveAlarms;

  /// No description provided for @noAlarms.
  ///
  /// In de, this message translates to:
  /// **'Keine Wecker'**
  String get noAlarms;

  /// No description provided for @durationDaysHours.
  ///
  /// In de, this message translates to:
  /// **'{days} T. {hours} Std.'**
  String durationDaysHours(int days, int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In de, this message translates to:
  /// **'{hours} Std. {minutes} Min.'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @durationMinutes.
  ///
  /// In de, this message translates to:
  /// **'{minutes} Min.'**
  String durationMinutes(int minutes);

  /// No description provided for @minutesN.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Minute} other{{count} Minuten}}'**
  String minutesN(int count);

  /// No description provided for @secondsN.
  ///
  /// In de, this message translates to:
  /// **'{count} Sekunden'**
  String secondsN(int count);

  /// No description provided for @hoursOffset.
  ///
  /// In de, this message translates to:
  /// **'{value} Std.'**
  String hoursOffset(String value);

  /// No description provided for @sameTime.
  ///
  /// In de, this message translates to:
  /// **'Gleiche Zeit'**
  String get sameTime;

  /// No description provided for @today.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In de, this message translates to:
  /// **'Morgen'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In de, this message translates to:
  /// **'Gestern'**
  String get yesterday;

  /// No description provided for @everyDay.
  ///
  /// In de, this message translates to:
  /// **'Täglich'**
  String get everyDay;

  /// No description provided for @workdays.
  ///
  /// In de, this message translates to:
  /// **'Werktags'**
  String get workdays;

  /// No description provided for @weekends.
  ///
  /// In de, this message translates to:
  /// **'Am Wochenende'**
  String get weekends;

  /// No description provided for @notScheduled.
  ///
  /// In de, this message translates to:
  /// **'Nicht geplant'**
  String get notScheduled;

  /// No description provided for @snoozedUntil.
  ///
  /// In de, this message translates to:
  /// **'Geschlummert bis {time}'**
  String snoozedUntil(String time);

  /// No description provided for @nextSkipped.
  ///
  /// In de, this message translates to:
  /// **'Nächster übersprungen'**
  String get nextSkipped;

  /// No description provided for @skipNext.
  ///
  /// In de, this message translates to:
  /// **'Nächsten überspringen'**
  String get skipNext;

  /// No description provided for @undoSkip.
  ///
  /// In de, this message translates to:
  /// **'Überspringen aufheben'**
  String get undoSkip;

  /// No description provided for @changeTime.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeit ändern'**
  String get changeTime;

  /// No description provided for @collapse.
  ///
  /// In de, this message translates to:
  /// **'Einklappen'**
  String get collapse;

  /// No description provided for @expand.
  ///
  /// In de, this message translates to:
  /// **'Aufklappen'**
  String get expand;

  /// No description provided for @pickDate.
  ///
  /// In de, this message translates to:
  /// **'Datum wählen'**
  String get pickDate;

  /// No description provided for @clearDate.
  ///
  /// In de, this message translates to:
  /// **'Datum entfernen'**
  String get clearDate;

  /// No description provided for @label.
  ///
  /// In de, this message translates to:
  /// **'Label'**
  String get label;

  /// No description provided for @sound.
  ///
  /// In de, this message translates to:
  /// **'Ton'**
  String get sound;

  /// No description provided for @soundCustom.
  ///
  /// In de, this message translates to:
  /// **'Eigene Datei …'**
  String get soundCustom;

  /// No description provided for @soundSilent.
  ///
  /// In de, this message translates to:
  /// **'Lautlos'**
  String get soundSilent;

  /// No description provided for @soundMorgenrot.
  ///
  /// In de, this message translates to:
  /// **'Morgenrot'**
  String get soundMorgenrot;

  /// No description provided for @soundLichtung.
  ///
  /// In de, this message translates to:
  /// **'Lichtung'**
  String get soundLichtung;

  /// No description provided for @soundGlockenspiel.
  ///
  /// In de, this message translates to:
  /// **'Glockenspiel'**
  String get soundGlockenspiel;

  /// No description provided for @soundPuls.
  ///
  /// In de, this message translates to:
  /// **'Puls'**
  String get soundPuls;

  /// No description provided for @soundKuechenuhr.
  ///
  /// In de, this message translates to:
  /// **'Küchenuhr'**
  String get soundKuechenuhr;

  /// No description provided for @soundTiefsee.
  ///
  /// In de, this message translates to:
  /// **'Tiefsee'**
  String get soundTiefsee;

  /// No description provided for @vibrate.
  ///
  /// In de, this message translates to:
  /// **'Vibration'**
  String get vibrate;

  /// No description provided for @gradualVolume.
  ///
  /// In de, this message translates to:
  /// **'Ansteigende Lautstärke'**
  String get gradualVolume;

  /// No description provided for @snoozeLength.
  ///
  /// In de, this message translates to:
  /// **'Schlummerdauer'**
  String get snoozeLength;

  /// No description provided for @delete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get undo;

  /// No description provided for @cityRemoved.
  ///
  /// In de, this message translates to:
  /// **'Stadt entfernt'**
  String get cityRemoved;

  /// No description provided for @removeCity.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get removeCity;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In de, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @done.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get done;

  /// No description provided for @open.
  ///
  /// In de, this message translates to:
  /// **'Öffnen'**
  String get open;

  /// No description provided for @off.
  ///
  /// In de, this message translates to:
  /// **'Aus'**
  String get off;

  /// No description provided for @never.
  ///
  /// In de, this message translates to:
  /// **'Nie'**
  String get never;

  /// No description provided for @clear.
  ///
  /// In de, this message translates to:
  /// **'Leeren'**
  String get clear;

  /// No description provided for @snooze.
  ///
  /// In de, this message translates to:
  /// **'Schlummern'**
  String get snooze;

  /// No description provided for @dismiss.
  ///
  /// In de, this message translates to:
  /// **'Beenden'**
  String get dismiss;

  /// No description provided for @stop.
  ///
  /// In de, this message translates to:
  /// **'Stopp'**
  String get stop;

  /// No description provided for @start.
  ///
  /// In de, this message translates to:
  /// **'Starten'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In de, this message translates to:
  /// **'Pausieren'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In de, this message translates to:
  /// **'Fortsetzen'**
  String get resume;

  /// No description provided for @reset.
  ///
  /// In de, this message translates to:
  /// **'Zurücksetzen'**
  String get reset;

  /// No description provided for @lap.
  ///
  /// In de, this message translates to:
  /// **'Runde'**
  String get lap;

  /// No description provided for @lapN.
  ///
  /// In de, this message translates to:
  /// **'Runde {n}'**
  String lapN(int n);

  /// No description provided for @fastest.
  ///
  /// In de, this message translates to:
  /// **'Schnellste'**
  String get fastest;

  /// No description provided for @slowest.
  ///
  /// In de, this message translates to:
  /// **'Langsamste'**
  String get slowest;

  /// No description provided for @copyToClipboard.
  ///
  /// In de, this message translates to:
  /// **'In Zwischenablage kopieren'**
  String get copyToClipboard;

  /// No description provided for @copied.
  ///
  /// In de, this message translates to:
  /// **'Kopiert'**
  String get copied;

  /// No description provided for @plusOneMinute.
  ///
  /// In de, this message translates to:
  /// **'+1:00'**
  String get plusOneMinute;

  /// No description provided for @unitH.
  ///
  /// In de, this message translates to:
  /// **'h'**
  String get unitH;

  /// No description provided for @unitM.
  ///
  /// In de, this message translates to:
  /// **'m'**
  String get unitM;

  /// No description provided for @unitS.
  ///
  /// In de, this message translates to:
  /// **'s'**
  String get unitS;

  /// No description provided for @saveAsPreset.
  ///
  /// In de, this message translates to:
  /// **'Als Vorlage speichern'**
  String get saveAsPreset;

  /// No description provided for @presetName.
  ///
  /// In de, this message translates to:
  /// **'Name der Vorlage'**
  String get presetName;

  /// No description provided for @timerExpired.
  ///
  /// In de, this message translates to:
  /// **'Timer abgelaufen'**
  String get timerExpired;

  /// No description provided for @upcomingAlarm.
  ///
  /// In de, this message translates to:
  /// **'Bevorstehender Wecker'**
  String get upcomingAlarm;

  /// No description provided for @dismissNow.
  ///
  /// In de, this message translates to:
  /// **'Jetzt beenden'**
  String get dismissNow;

  /// No description provided for @missedAlarm.
  ///
  /// In de, this message translates to:
  /// **'Verpasster Wecker'**
  String get missedAlarm;

  /// No description provided for @searchCity.
  ///
  /// In de, this message translates to:
  /// **'Stadt oder Land suchen'**
  String get searchCity;

  /// No description provided for @noCitiesFound.
  ///
  /// In de, this message translates to:
  /// **'Keine Stadt gefunden'**
  String get noCitiesFound;

  /// No description provided for @homeTime.
  ///
  /// In de, this message translates to:
  /// **'Heimat'**
  String get homeTime;

  /// No description provided for @nightMode.
  ///
  /// In de, this message translates to:
  /// **'Nachtmodus'**
  String get nightMode;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @moreOptions.
  ///
  /// In de, this message translates to:
  /// **'Weitere Optionen'**
  String get moreOptions;

  /// No description provided for @privacy.
  ///
  /// In de, this message translates to:
  /// **'Datenschutz'**
  String get privacy;

  /// No description provided for @licenses.
  ///
  /// In de, this message translates to:
  /// **'Lizenzen'**
  String get licenses;

  /// No description provided for @version.
  ///
  /// In de, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @trayOpen.
  ///
  /// In de, this message translates to:
  /// **'QBTA Uhr öffnen'**
  String get trayOpen;

  /// No description provided for @trayQuit.
  ///
  /// In de, this message translates to:
  /// **'Beenden'**
  String get trayQuit;

  /// No description provided for @windowMinimize.
  ///
  /// In de, this message translates to:
  /// **'Minimieren'**
  String get windowMinimize;

  /// No description provided for @windowMaximize.
  ///
  /// In de, this message translates to:
  /// **'Maximieren'**
  String get windowMaximize;

  /// No description provided for @windowClose.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get windowClose;

  /// No description provided for @channelAlarm.
  ///
  /// In de, this message translates to:
  /// **'Klingelnde Wecker'**
  String get channelAlarm;

  /// No description provided for @channelUpcoming.
  ///
  /// In de, this message translates to:
  /// **'Bevorstehende Wecker'**
  String get channelUpcoming;

  /// No description provided for @channelMissed.
  ///
  /// In de, this message translates to:
  /// **'Verpasste Wecker'**
  String get channelMissed;

  /// No description provided for @channelTimerRunning.
  ///
  /// In de, this message translates to:
  /// **'Laufende Timer'**
  String get channelTimerRunning;

  /// No description provided for @channelTimerDone.
  ///
  /// In de, this message translates to:
  /// **'Abgelaufene Timer'**
  String get channelTimerDone;

  /// No description provided for @channelStopwatch.
  ///
  /// In de, this message translates to:
  /// **'Stoppuhr'**
  String get channelStopwatch;

  /// No description provided for @sectionAppearance.
  ///
  /// In de, this message translates to:
  /// **'Darstellung'**
  String get sectionAppearance;

  /// No description provided for @sectionDesktop.
  ///
  /// In de, this message translates to:
  /// **'Desktop'**
  String get sectionDesktop;

  /// No description provided for @sectionData.
  ///
  /// In de, this message translates to:
  /// **'Daten'**
  String get sectionData;

  /// No description provided for @sectionAbout.
  ///
  /// In de, this message translates to:
  /// **'Info'**
  String get sectionAbout;

  /// No description provided for @theme.
  ///
  /// In de, this message translates to:
  /// **'Design'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In de, this message translates to:
  /// **'Wie System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get themeDark;

  /// No description provided for @colorScheme.
  ///
  /// In de, this message translates to:
  /// **'Farbschema'**
  String get colorScheme;

  /// No description provided for @colorSchemeHint.
  ///
  /// In de, this message translates to:
  /// **'„QBTA“ sieht auf allen Geräten gleich aus. „Systemfarben“ übernimmt die Farben deines Hintergrundbilds (Android 12+).'**
  String get colorSchemeHint;

  /// No description provided for @schemeDefault.
  ///
  /// In de, this message translates to:
  /// **'QBTA (Standard)'**
  String get schemeDefault;

  /// No description provided for @schemeDynamic.
  ///
  /// In de, this message translates to:
  /// **'Systemfarben'**
  String get schemeDynamic;

  /// No description provided for @schemeBlue.
  ///
  /// In de, this message translates to:
  /// **'Blau'**
  String get schemeBlue;

  /// No description provided for @schemeTeal.
  ///
  /// In de, this message translates to:
  /// **'Petrol'**
  String get schemeTeal;

  /// No description provided for @schemeGreen.
  ///
  /// In de, this message translates to:
  /// **'Grün'**
  String get schemeGreen;

  /// No description provided for @schemeAmber.
  ///
  /// In de, this message translates to:
  /// **'Bernstein'**
  String get schemeAmber;

  /// No description provided for @schemeOrange.
  ///
  /// In de, this message translates to:
  /// **'Orange'**
  String get schemeOrange;

  /// No description provided for @schemeRed.
  ///
  /// In de, this message translates to:
  /// **'Rot'**
  String get schemeRed;

  /// No description provided for @schemePink.
  ///
  /// In de, this message translates to:
  /// **'Pink'**
  String get schemePink;

  /// No description provided for @schemePurple.
  ///
  /// In de, this message translates to:
  /// **'Lila'**
  String get schemePurple;

  /// No description provided for @clockStyle.
  ///
  /// In de, this message translates to:
  /// **'Uhrstil'**
  String get clockStyle;

  /// No description provided for @digital.
  ///
  /// In de, this message translates to:
  /// **'Digital'**
  String get digital;

  /// No description provided for @analog.
  ///
  /// In de, this message translates to:
  /// **'Analog'**
  String get analog;

  /// No description provided for @showSeconds.
  ///
  /// In de, this message translates to:
  /// **'Sekunden anzeigen'**
  String get showSeconds;

  /// No description provided for @hourFormat.
  ///
  /// In de, this message translates to:
  /// **'24-Stunden-Format'**
  String get hourFormat;

  /// No description provided for @automatic.
  ///
  /// In de, this message translates to:
  /// **'Automatisch'**
  String get automatic;

  /// No description provided for @hour24.
  ///
  /// In de, this message translates to:
  /// **'24 Stunden'**
  String get hour24;

  /// No description provided for @hour12.
  ///
  /// In de, this message translates to:
  /// **'12 Stunden'**
  String get hour12;

  /// No description provided for @startScreen.
  ///
  /// In de, this message translates to:
  /// **'Startbildschirm'**
  String get startScreen;

  /// No description provided for @homeTimeZone.
  ///
  /// In de, this message translates to:
  /// **'Heimatzeitzone'**
  String get homeTimeZone;

  /// No description provided for @systemDefault.
  ///
  /// In de, this message translates to:
  /// **'Wie System'**
  String get systemDefault;

  /// No description provided for @autoHomeClock.
  ///
  /// In de, this message translates to:
  /// **'Heimatzeit automatisch anzeigen'**
  String get autoHomeClock;

  /// No description provided for @autoHomeClockBody.
  ///
  /// In de, this message translates to:
  /// **'Auf Reisen zusätzlich die Uhrzeit zu Hause anzeigen'**
  String get autoHomeClockBody;

  /// No description provided for @silenceAfter.
  ///
  /// In de, this message translates to:
  /// **'Automatisch verstummen nach'**
  String get silenceAfter;

  /// No description provided for @alarmVolume.
  ///
  /// In de, this message translates to:
  /// **'Lautstärke'**
  String get alarmVolume;

  /// No description provided for @volumeButtons.
  ///
  /// In de, this message translates to:
  /// **'Lautstärketasten'**
  String get volumeButtons;

  /// No description provided for @volumeButtonsVolume.
  ///
  /// In de, this message translates to:
  /// **'Lautstärke ändern'**
  String get volumeButtonsVolume;

  /// No description provided for @firstWeekday.
  ///
  /// In de, this message translates to:
  /// **'Woche beginnt am'**
  String get firstWeekday;

  /// No description provided for @languageDefault.
  ///
  /// In de, this message translates to:
  /// **'Gemäß Sprache'**
  String get languageDefault;

  /// No description provided for @upcomingNotice.
  ///
  /// In de, this message translates to:
  /// **'Hinweis auf bevorstehende Wecker'**
  String get upcomingNotice;

  /// No description provided for @upcomingNoticeBody.
  ///
  /// In de, this message translates to:
  /// **'2 Stunden vorher, mit „Jetzt beenden“'**
  String get upcomingNoticeBody;

  /// No description provided for @permissionsTitle.
  ///
  /// In de, this message translates to:
  /// **'Berechtigungen für Wecker'**
  String get permissionsTitle;

  /// No description provided for @permissionsCheck.
  ///
  /// In de, this message translates to:
  /// **'Prüfen, ob Wecker zuverlässig klingeln können'**
  String get permissionsCheck;

  /// No description provided for @permissionsIntro.
  ///
  /// In de, this message translates to:
  /// **'Damit Wecker zuverlässig klingeln, braucht die App diese Berechtigungen. Es werden keine Daten erhoben oder versendet.'**
  String get permissionsIntro;

  /// No description provided for @permNotifications.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen'**
  String get permNotifications;

  /// No description provided for @permNotificationsBody.
  ///
  /// In de, this message translates to:
  /// **'Für Wecker, Timer und Stoppuhr'**
  String get permNotificationsBody;

  /// No description provided for @permExactAlarms.
  ///
  /// In de, this message translates to:
  /// **'Wecker und Erinnerungen'**
  String get permExactAlarms;

  /// No description provided for @permExactAlarmsBody.
  ///
  /// In de, this message translates to:
  /// **'Damit Wecker auf die Sekunde genau klingeln'**
  String get permExactAlarmsBody;

  /// No description provided for @permFullScreen.
  ///
  /// In de, this message translates to:
  /// **'Vollbild-Benachrichtigungen'**
  String get permFullScreen;

  /// No description provided for @permFullScreenBody.
  ///
  /// In de, this message translates to:
  /// **'Weckbildschirm auch bei gesperrtem Gerät'**
  String get permFullScreenBody;

  /// No description provided for @permBattery.
  ///
  /// In de, this message translates to:
  /// **'Akkuoptimierung'**
  String get permBattery;

  /// No description provided for @permBatteryBody.
  ///
  /// In de, this message translates to:
  /// **'Akkuoptimierung für diese App deaktivieren'**
  String get permBatteryBody;

  /// No description provided for @permBatteryVendorBody.
  ///
  /// In de, this message translates to:
  /// **'Geräte von {vendor} beenden Apps oft im Hintergrund. Bitte Akkuoptimierung deaktivieren und Autostart erlauben.'**
  String permBatteryVendorBody(String vendor);

  /// No description provided for @timerSound.
  ///
  /// In de, this message translates to:
  /// **'Timerton'**
  String get timerSound;

  /// No description provided for @launchAtStartup.
  ///
  /// In de, this message translates to:
  /// **'Mit System starten'**
  String get launchAtStartup;

  /// No description provided for @launchAtStartupBody.
  ///
  /// In de, this message translates to:
  /// **'Wecker klingeln nur, solange die App läuft (auch im Tray)'**
  String get launchAtStartupBody;

  /// No description provided for @closeToTray.
  ///
  /// In de, this message translates to:
  /// **'Beim Schließen in den Tray'**
  String get closeToTray;

  /// No description provided for @closeToTrayBody.
  ///
  /// In de, this message translates to:
  /// **'Die App läuft im Hintergrund weiter'**
  String get closeToTrayBody;

  /// No description provided for @missedCatchUp.
  ///
  /// In de, this message translates to:
  /// **'Verpasste Wecker nachholen bis'**
  String get missedCatchUp;

  /// No description provided for @desktopLimitTitle.
  ///
  /// In de, this message translates to:
  /// **'Hinweis zum Standby'**
  String get desktopLimitTitle;

  /// No description provided for @desktopLimitBody.
  ///
  /// In de, this message translates to:
  /// **'Im Standby kann ein PC nicht klingeln. Verpasste Wecker werden nach dem Aufwachen nachgeholt oder gemeldet.'**
  String get desktopLimitBody;

  /// No description provided for @exportData.
  ///
  /// In de, this message translates to:
  /// **'Daten exportieren'**
  String get exportData;

  /// No description provided for @exportDataBody.
  ///
  /// In de, this message translates to:
  /// **'Wecker, Weltuhr, Vorlagen und Einstellungen als JSON-Datei'**
  String get exportDataBody;

  /// No description provided for @exportDone.
  ///
  /// In de, this message translates to:
  /// **'Export gespeichert'**
  String get exportDone;

  /// No description provided for @importData.
  ///
  /// In de, this message translates to:
  /// **'Daten importieren'**
  String get importData;

  /// No description provided for @importModeQuestion.
  ///
  /// In de, this message translates to:
  /// **'Vorhandene Daten ersetzen oder ergänzen?'**
  String get importModeQuestion;

  /// No description provided for @importMerge.
  ///
  /// In de, this message translates to:
  /// **'Ergänzen'**
  String get importMerge;

  /// No description provided for @importReplace.
  ///
  /// In de, this message translates to:
  /// **'Ersetzen'**
  String get importReplace;

  /// No description provided for @importDone.
  ///
  /// In de, this message translates to:
  /// **'Import abgeschlossen'**
  String get importDone;

  /// No description provided for @importFailed.
  ///
  /// In de, this message translates to:
  /// **'Import fehlgeschlagen: {reason}'**
  String importFailed(String reason);

  /// No description provided for @wipeData.
  ///
  /// In de, this message translates to:
  /// **'Alle Daten löschen'**
  String get wipeData;

  /// No description provided for @wipeDataBody.
  ///
  /// In de, this message translates to:
  /// **'Wecker, Timer, Weltuhr und Einstellungen'**
  String get wipeDataBody;

  /// No description provided for @wipeConfirm.
  ///
  /// In de, this message translates to:
  /// **'Alle Daten dieser App werden unwiderruflich gelöscht.'**
  String get wipeConfirm;

  /// No description provided for @wipeDone.
  ///
  /// In de, this message translates to:
  /// **'Alle Daten gelöscht'**
  String get wipeDone;

  /// No description provided for @privacyIntro.
  ///
  /// In de, this message translates to:
  /// **'Diese App erhebt keine Daten. Sie funktioniert vollständig ohne Internet.'**
  String get privacyIntro;

  /// No description provided for @privacyNoNetworkTitle.
  ///
  /// In de, this message translates to:
  /// **'Kein Netzwerk'**
  String get privacyNoNetworkTitle;

  /// No description provided for @privacyNoNetworkBody.
  ///
  /// In de, this message translates to:
  /// **'Die App baut keine Netzwerkverbindungen auf. Unter Android fehlt ihr sogar die Berechtigung dafür, im Flatpak (Linux) wird kein Netzwerkzugriff gewährt. Unter Windows stellt das der öffentlich prüfbare Code sicher. Zeitzonen und Städte sind in der App enthalten.'**
  String get privacyNoNetworkBody;

  /// No description provided for @privacyNoTrackingTitle.
  ///
  /// In de, this message translates to:
  /// **'Keine Analyse, keine Werbung'**
  String get privacyNoTrackingTitle;

  /// No description provided for @privacyNoTrackingBody.
  ///
  /// In de, this message translates to:
  /// **'Keine Statistiken, keine Absturzberichte, keine Werbe-IDs, keine Konten, keine Google-Dienste.'**
  String get privacyNoTrackingBody;

  /// No description provided for @privacyStorageTitle.
  ///
  /// In de, this message translates to:
  /// **'Was gespeichert wird'**
  String get privacyStorageTitle;

  /// No description provided for @privacyStorageBody.
  ///
  /// In de, this message translates to:
  /// **'Nur deine Wecker, Timer, Weltuhr-Städte, Stoppuhr-Runden und Einstellungen – ausschließlich im privaten Speicher der App auf diesem Gerät. Unter Android ist die Cloud-Sicherung deaktiviert.'**
  String get privacyStorageBody;

  /// No description provided for @privacyPermissionsTitle.
  ///
  /// In de, this message translates to:
  /// **'Berechtigungen'**
  String get privacyPermissionsTitle;

  /// No description provided for @privacyPermissionsBody.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen, exakte Wecker, Vollbild-Weckbildschirm, Vibration und Start nach dem Hochfahren – nur damit Wecker zuverlässig klingeln. Kein Standort, keine Kontakte, kein Speicherzugriff.'**
  String get privacyPermissionsBody;

  /// No description provided for @privacyControlTitle.
  ///
  /// In de, this message translates to:
  /// **'Deine Kontrolle'**
  String get privacyControlTitle;

  /// No description provided for @privacyControlBody.
  ///
  /// In de, this message translates to:
  /// **'Unter Einstellungen › Daten kannst du alles exportieren oder vollständig löschen.'**
  String get privacyControlBody;

  /// No description provided for @privacySourceTitle.
  ///
  /// In de, this message translates to:
  /// **'Offener Quellcode'**
  String get privacySourceTitle;

  /// No description provided for @privacySourceBody.
  ///
  /// In de, this message translates to:
  /// **'Der Quellcode ist öffentlich und kann geprüft werden.'**
  String get privacySourceBody;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
