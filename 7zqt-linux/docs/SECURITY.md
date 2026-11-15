# Engine- und Integrationsreview

Prüfdatum: 15.11.2026. Die GitHub-Release-API von `ip7z/7zip` nennt 26.06
als neuesten stabilen Release. Release Notes: „Some bugs and vulnerabilities
were fixed.“ URL und SHA des Tags sind in `upstream.lock` festgehalten.
Das offizielle Quellarchiv wurde heruntergeladen; SHA256 stimmt mit dem
von GitHub ausgewiesenen Asset-Digest überein.

Die vollständigen Änderungen von 26.01 auf 26.06 wurden über den gemeinsamen
Git-Vorfahren dreiseitig in den Qt-Port integriert. Kein Austausch einer DLL,
kein Wrapper um ein fremdes CLI: Archiver und Dateimanager kompilieren denselben
integrierten Engine-Quellstand. Bestehende Linux-Abgrenzungen in Agent/FSFolder
bleiben erhalten. Notwendige Portanpassungen: entfernte MultiStream.cpp aus
CMake; Defs.h → WinDefs.h in Qt-Dateien; neue NT-Status-Typen nur unter _WIN32.

Zusätzliche Korrekturen gegenüber dem Starter:

- Während Formatinitialisierung Signale blockieren, damit vorgewähltes ZIP
  nicht durch den ersten Combo-Eintrag ersetzt wird.
- Installer prüft alle Zielkonflikte vor dem Schreiben. Fremde Menüdateien,
  Icons, ersetzte AppImages und Symlinks bleiben erhalten. Eine SHA256-Quittung
  kennzeichnet die eigene Imagekopie; Installation/Entfernung sind gesperrt
  gegen konkurrierende Aufrufe desselben Installers.
- Desktop-Exec-Argumente berücksichtigen beide Escape-Ebenen; Prozentzeichen,
  Zeilenumbrüche, Tabs, Backslashes und Anführungszeichen werden transportiert.
- Kein Shell-Aufruf für Dateiauswahl, kein automatisches -y, kein implizites Löschen.
- -spd behandelt Wildcards in ausgewählten Dateinamen als Literal. Relative
  Quellpfade verhindern das Speichern absoluter Benutzerverzeichnisse.
- Archivbasen `.`/`..` werden beim Entpackordner zu `Archiv`; tote Symlinks
  zählen als Namenskollision. Nichtlokale URLs werden abgelehnt.
- Keine ungeprüfte KF6.29-Versionsheuristik: Standard ist Untermenü;
  flache Darstellung ist eine explizite Nutzereinstellung.

Grenzen: SHA256 ist kein kryptografischer Release-Signaturnachweis. Der
Installer schützt vor unbeabsichtigtem Überschreiben, ist aber keine Grenze
gegen einen gleichzeitig böswillig agierenden Prozess desselben Benutzers.
Namenswahl bei Quick-Add ist keine globale Sperre gegen andere Archivierer.
Auswahl über unterschiedliche Wurzelordner wird eindeutig abgelehnt statt
absolute Pfade im Archiv offenzulegen. Die Traversal-/Symlink-Regressionsfälle
ersetzen kein Fuzzing sämtlicher Archivformate. Insbesondere RAR-Korpus,
verschachtelte Archive und vollständige Desktop-/AppImage-Abnahme bleiben
als separate Release-Gates zu prüfen.

Qt-Kompatibilität: Der Speichercallback verwendet eine blockierende Funktor-
Übergabe an den GUI-Thread statt der unter Qt6.4 zu langen String-Überladung.
Der echte Worker/GUI-Abbruch ist als zusätzlicher interaktiver Test enthalten.
