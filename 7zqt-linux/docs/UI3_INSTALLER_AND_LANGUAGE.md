# Installer-Start und deutsche Oberfläche

## Start aus einem Download- oder anderen Ordner

Beim normalen Start außerhalb von `${XDG_DATA_HOME:-~/.local/share}/7zqt-plasma6/7zqt.AppImage` erscheint ein echter Qt-Installationsdialog:

- **Installieren und Download entfernen:** Integration installieren, die verwaltete Imagekopie anhand von SHA256 und Besitzbeleg prüfen, anschließend die ursprüngliche Download-Datei entfernen und die verwaltete AppImage starten.
- **Download behalten:** Gleich installieren und die verwaltete AppImage starten; die ursprüngliche Datei bleibt ausdrücklich erhalten.
- **Abbrechen:** Download erhalten, keine Integration installieren.

Die verwaltete AppImage startet anschließend direkt. Es gibt keine erneute Installer-Schleife. FUSE-freier Start funktioniert beim Übergang ebenfalls. Argumente und Dateinamen werden ohne Shell-Auswertung weitergereicht. Menüs und Anwendungsstarter zeigen auf den verwalteten Speicherort.

Bei Installationsfehlern bleibt der Download erhalten. Veränderte Dateien und Symlinks werden nicht als Download gelöscht. Ist nur das Entfernen nicht möglich, wird der Fehler angezeigt und die installierte Anwendung trotzdem gestartet. Die gezielt aufgerufenen Diagnose-/CLI-Schalter wie `--7zqt-exec` und `--selftest` bleiben skriptfähig; `--selftest` behält die Eingabedatei.

## Sprache

7zFM und das eigenständige Archivprogramm verwenden nun dieselbe Auswahl:

1. Ausdrücklich gewählte Sprache aus `[Options] Lang`.
2. Ohne gespeicherte Auswahl: Sprache des Systems.
3. Ohne passende Übersetzungsdatei: Englisch.

**Systemsprache** und **Englisch** sind in den Optionen getrennt auswählbar; Englisch wird mit dem bestehenden `-`-Sentinel gespeichert. Das behebt insbesondere den Fall „7zFM deutsch, Entpack-/Archivdialog englisch“.

Die vorhandenen nummerierten 7-Zip-Sprachdateien bleiben maßgeblich. Für Linux-/Qt-spezifische Texte gibt es eine deutsche Ergänzung: Installer, Tooltips, Papierkorb, Prüfsummenauswahl, Eigenschaften, zusätzliche Bedien- und Fehlermeldungen. `qtbase_de.qm` wird für Qt-eigene Dateidialoge und Schaltflächen mitgeliefert. Spaltenüberschriften und Eigenschaftsnamen verwenden wie beim Windows-Original `LangString(1000 + propID)`; die Spalten reagieren auch auf einen Sprachwechsel im geöffneten 7zFM.

## Tatsächlich geprüft

| Status | Prüfung |
|---|---|
| OK | Native Builds von 7zqt, 7zqt_fm und echtem Dialogtest |
| OK | Automatisch Deutsch, erzwungen Englisch bei deutscher Umgebung, erzwungen Deutsch bei englischer Umgebung |
| OK | Sprachwechsel in geöffnetem FM einschließlich Menü, Toolbar, Größe und Änderungszeit |
| OK | 16 Dialogvarianten EN/DE × hell/dunkel × 100/125/150/200 % |
| OK | Fünf echte Installer-Fälle: Abbruch, Download behalten, Download entfernen, fremde Menüdatei, Download ohne Schreibrecht; laufender FM-Prozess verweist per APPIMAGE auf die verwaltete Datei |
| OK | 59 Regressionstests und 13 Archivtests über die finale AppImage; Schutz gegen Austausch der Download-Datei, Symlinks, geänderte Zielkopien und versehentliches Entfernen der verwalteten Datei |
| BLOCKED | Produktionsfreigabe: vollständige Plasma-/Dolphin-Abnahme gemäß acceptance.json steht weiterhin aus |

Reproduzierbare Aufrufe aus dem Projektordner:

```bash
SEVENZIP_BUILD=BUILD QT_QPA_PLATFORM=offscreen python3 -m unittest discover -s tests -v
bash tests/language-startup.sh BUILD SOURCE
bash tests/dialog-matrix.sh BUILD SOURCE OUT
bash tests/appimage-installer.sh IMAGE BUILD/CPP/7zip/UI/Qt/plasma6_dialog_test OUT
bash tests/appimage-smoke.sh IMAGE
bash tests/appimage-gui.sh IMAGE BUILD/CPP/7zip/UI/Qt/plasma6_dialog_test OUT
```

Protokolle: `logs/ui3-*.log`. Screenshots: [Installer](SCREENSHOTS/ui3/installer-remove-de.png), [gestarteter 7zFM](SCREENSHOTS/ui3/installed-remove-de.png), [Archivdialog](SCREENSHOTS/ui3/compress-de.png), [Entpackdialog](SCREENSHOTS/ui3/extract-de.png).

Die alten Test-AppImages bleiben zum Vergleichen erhalten. Die neue Datei unter `test-builds/` ist weiterhin ausdrücklich eine experimentelle Testversion.
