# Datenschutzerklärung / Privacy Policy – QBTA Uhr

*Deutsch unten · English below*

## Deutsch

**Kurz: Die App erhebt keine Daten. Sie funktioniert vollständig ohne Internet.**

- **Kein Netzwerk.** Die App baut keine Netzwerkverbindungen auf. Unter Android
  fehlt ihr die Berechtigung `INTERNET`, und das Flatpak (Linux) erhält keinen
  Netzwerkzugriff – dort ist es also technisch ausgeschlossen. Unter Windows
  (und bei .deb/AppImage) gibt es keine solche Sandbox: Das MSIX-Paket fordert
  zwar keine Internet-Fähigkeit an, Win32-Apps werden davon aber nicht
  eingeschränkt. Dort garantiert der (öffentliche, automatisch geprüfte) Code,
  dass keine Verbindungen aufgebaut werden. Zeitzonendaten (IANA tzdata) und
  die Städteliste (GeoNames) sind in der App enthalten.
- **Keine Analyse, keine Werbung.** Keine Statistiken, keine Absturzberichte,
  keine Werbe-IDs, keine Konten, keine Google-Play-Dienste, kein Firebase.
- **Was gespeichert wird.** Nur deine Wecker, Timer, Timer-Vorlagen,
  Weltuhr-Städte, Stoppuhr-Runden und Einstellungen – ausschließlich im privaten
  Speicher der App auf diesem Gerät:
  - Android: interner App-Speicher (Cloud-Sicherung und Geräteübertragung sind
    deaktiviert),
  - Linux: `~/.local/share/qbta-uhr`,
  - Windows: `%LOCALAPPDATA%\QBTA-Uhr`.
  Eigene Weckertöne werden in dieses Verzeichnis kopiert.
- **Berechtigungen (Android).** Benachrichtigungen, exakte Wecker,
  Vollbild-Weckbildschirm, Vordergrunddienst (Klingeln), Vibration, Wach-Halten
  und Start nach dem Hochfahren – nur damit Wecker zuverlässig klingeln.
  Kein Standort, keine Kontakte, kein Speicherzugriff (eigene Töne werden über
  die Dateiauswahl des Systems geöffnet).
- **Zwischenablage.** Nur wenn du in der Stoppuhr „Kopieren“ wählst.
- **Deine Kontrolle.** Unter *Einstellungen › Daten* lassen sich alle Daten als
  JSON exportieren oder vollständig löschen. Beim Deinstallieren werden alle
  Daten entfernt (Linux/Windows: Verzeichnis ggf. manuell löschen).
- **Quellcode.** Öffentlich und prüfbar.

## English

**In short: the app collects no data. It works entirely without the internet.**

The app never opens network connections. On Android (no `INTERNET`
permission) and in the Flatpak (no network) this is enforced by the OS; on
Windows and other Linux packages there is no such sandbox, so it is guaranteed
by the public, automatically checked source code. No analytics, crash
reports, ads, accounts or Google services. It stores only your alarms, timers,
presets, world clock cities, stopwatch laps and settings in the app's private
storage on your device (Android cloud backup disabled). Android permissions are
used solely to ring alarms reliably. You can export or delete all data under
*Settings › Data*.
