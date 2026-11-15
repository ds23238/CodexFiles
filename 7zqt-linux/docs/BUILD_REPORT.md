Aktueller Stand: [UI4-Dialogprüfung](DIALOG_AUDIT.md) und [desktopübergreifende Testmatrix](DESKTOP_SUPPORT.md). Die folgenden bisherigen Belege bleiben als historische Dokumentation erhalten.

# Build- und Abnahmebericht

**15.11.2026: experimentelles Test-AppImage vorhanden; Produktionsfreigabe weiterhin BLOCKED.**
Dies ist ein implementierter und geprüfter **Quellzwischenstand**, keine
vollständige Abnahme aller im Auftrag verlangten Desktop-/Paketierungsfunktionen.
Abgabeziel: privates Repository `ds23238/CodexFiles`, Branch `main`,
Projektpfad `7zqt-plasma6/`. Die erste Quellabgabe ist als Commit
`b83f026d75c6e71c3d62e52103576e575e6f6169` per Push und GitHub-API bestätigt.
Nachfolgende Kompatibilitätskorrekturen stehen in den folgenden Commits auf main;
die begleitende Meldung nennt den endgültig bestätigten HEAD.

## Nachtrag: ausdrücklich angefordertes Test-AppImage

Der Auftraggeber hat anschließend ausdrücklich erlaubt, trotz offener
Produktions-Gates ein **zu testendes AppImage zu bauen und direkt zu committen**.
Der Builder bietet dafür den gekennzeichneten Modus `--test-build`; reguläre
Produktionspaketierung bleibt gesperrt. [Download/Testanleitung](../test-builds/README.md),
[Image-Prüfsumme](../test-builds/SHA256SUMS).

Das Image ist 47.991.288 Bytes groß (45,8 MiB), enthält Engine 26.06, Qt, Python,
XCB, Offscreen und die vollständigen clientseitigen Wayland-Integrationsplugins.
Der separiert heruntergeladene AppImage-Runtime ist per SHA256 fixiert.
Dateirechte wurden für andere ausführende Benutzer korrigiert; Lizenztexte,
Paketquellen-/Versionsliste und Testversionshinweis sind im Image enthalten.
Der interne Menüdispatcher startet die bereits gebündelte Binary direkt,
vermeidet also ein unnötiges erneutes Öffnen desselben Images.

**51 Tests PASS**, wobei die 13 Engine-Tests über exakt das ausgelieferte
AppImage laufen. Zusätzlich bestehen der echte Erst-/Zweitstart im isolierten
Profil, unveränderte Datei-Hashes/mtimes beim Zweitstart, Aktion über die stabile
Kopie nach Umbenennen des Downloads und Deinstallation bei erhaltenem fremdem
Menü. Der tatsächliche FM startet sichtbar unter X11 und rendert unter Weston/
Wayland eine echte Fensteraufnahme. FUSE-freie Ausführung wurde verwendet;
echtes FUSE-Mounting und die vollständige Plasma6-Zieldistro bleiben offen.

Belege: [51 Tests](logs/test-appimage-all-tests.log),
[Build](logs/test-appimage-build.log), [Lifecycle](logs/test-appimage-lifecycle.log),
[GUI](logs/test-appimage-gui.log),
[Wayland-Aufnahme](SCREENSHOTS/test-appimage/appimage-wayland.png).
Ein vorheriger Wayland-FM-Selbsttest scheiterte ausschließlich an Clipboard-
Tests bei Westons fehlendem Eingabegerät (`no wl_seats`). Dieser nicht bestandene
Versuch bleibt [protokolliert](logs/test-appimage-wayland-clipboard-initial.log);
der endgültige Wayland-GUI-Nachweis verwendet den echten Screenshotpfad des FM.
Keine Produktionsfreigabe und kein GitHub-Release werden daraus abgeleitet.

## Umgebung und Quellen

Isolierter Docker-Runner, Task-Nutzer UID 1000, x86_64, Debian 13.7,
glibc 2.41, GCC 14.2.0, CMake 3.31.6, Ninja 1.12.1, Qt 6.8.2,
KDE Frameworks/KIO 6.13.0, Dolphin 25.04.3, installierte Plasma-Pakete 6.3.6,
Weston 14.0.2. Genaue Paketversionen: [environment.log](logs/environment.log).
Das Vorhandensein der Plasma-Pakete bedeutet keine bestandene Plasma-Sitzung.

- Qt-Upstream: `9704bf4ac770f1491d24381afc09b801cd4ea4a8`.
- Engine-Basis 26.01: `8c63d71ff886bda90c86db28466287f977374237`.
- Offizielle Engine 26.06: `d3296e39e1f1f92c7b41c0c3848e65640428d42d`.
- Offizielles Quellarchiv SHA256:
  `a4e374c8f864f51df48c2cfd0e1413ec3b2ea030deae852d6a655402ebb61ac4`.
- `upstream.lock` und `patches/SHA256SUMS` fixieren Quelle und Änderungen.
- Frische Rekonstruktion: 1377 Quelldateien, gleiche Inhalte wie geprüfter
  Entwicklungsbaum (Windows-dsp/dsw-Zeilenenden normalisiert), Baumhash
  `4e4ffe288c50328b5dd923daccb7bbf1491e1768d3c0243cbace7f9bc6076148`.
  [Rekonstruktionslog](logs/reconstruction.log).

## Tatsächlich ausgeführte Prüfungen

Unveränderter Upstream wurde zuerst mit CMake/Ninja gebaut (411 Schritte).
Danach erfolgten Engine-/Layoutintegration und Fehlerkorrekturen. Der unabhängige
Neubau aus rekonstruierten Quellen umfasst 435 Schritte einschließlich des
Qt-Dialogtestprogramms. [Baseline](logs/build-baseline.log),
[Clean-Build](logs/build-clean.log).

Befehle im Runner (Quell-/Buildpfade sind frei wählbar):

```bash
bash scripts/build.sh /workspace/work/reconstructed /workspace/work/build-clean
bash scripts/test.sh /workspace/work/build-clean
bash tests/dialog-matrix.sh /workspace/work/build-port /workspace/work/port docs/SCREENSHOTS
bash tests/gui-workflow.sh /workspace/work/build-port docs/SCREENSHOTS
bash tests/desktop-x11.sh /workspace/work/build-clean docs/SCREENSHOTS
SPECIAL_PATHS=1 bash tests/desktop-x11.sh /workspace/work/build-clean docs/SCREENSHOTS/special-paths
bash tests/dialog-wayland.sh /workspace/work/build-clean docs/SCREENSHOTS
```

- **50 Tests PASS**: 34 ursprüngliche/gehärtete Integrations-/AppRun-/Sicherheitstests,
  13 echte Engine-Tests, zwei zusätzliche Mixed-Parent-/Wurzelordner-Tests und
  ein Test gegen Paketierung ohne Abnahme. Ohne `SEVENZIP_BUILD` werden die
  13 Engine-Tests ausdrücklich übersprungen; `scripts/test.sh` setzt diese
  Variable und der protokollierte Endlauf enthält keine übersprungenen Tests.
  [Endlauf](logs/final-tests.log).
- Original-Engine-Roundtrips 7z/ZIP, zusätzlich unabhängiger ZIP-Leser aus Python;
  Unicode, führende -/@, Prozent, Quotes, Tabs/Newlines und Literal-Wildcards;
  AES-256/verschlüsselte Header/falsches Passwort, Volumes, Updates,
  Abbruch ohne Quelldateilöschung, vier Hashmethoden, kaputte Archive sowie
  Traversal-/Symlink-Test. [13 Backend-Tests](logs/backend-port.log).
- **Dateimanager-Selbsttest PASS** im Endlauf, einschließlich Original-Icons,
  Zweipanelstruktur und Meldungs-/Clipboard-Prüfungen. Eine veraltete Erwartung
  zu ShowRealFileIcons wurde an das bereits dokumentierte Verhalten lokaler
  Ordner angepasst; keine produktive Modelländerung dafür.
- **16 Dialogvarianten PASS**: Deutsch/Englisch × hell/dunkel × 100/125/150/200 %.
  Echte Qt-Widgets, Format-/Methodenkaskade, Verschlüsselung, Optionsdialog,
  Zweispaltigkeit, kleine Fenstergröße/Scrollbereich und Cancel.
  [Matrixlog](logs/dialog-matrix.log). Dunkeltest verwendet eine Fusion-Palette;
  dies ist kein Nachweis für alle Breeze-/KDE-Themen.
- **Nativer GUI-Roundtrip PASS**: 24 MiB Zufallsdatei mit tatsächlichem `7zqt`
  komprimiert, sichtbarer Engine-Fortschritt aufgenommen, über echten
  Entpackdialog zurückgelesen und byteweise verglichen.
  [GUI-Log](logs/gui-workflow.log), [Fortschritt](SCREENSHOTS/actual-progress.png),
  [Entpackdialog](SCREENSHOTS/actual-extract.png).
- **Dolphin-Klickpfad PASS**: echter Dolphin-Prozess unter Xvfb, installiertes
  7-Zip-Untermenü, Auswahl einer Datei, ZIP-Menüaktion, erzeugtes Archiv mit
  `7zz t` geprüft. Auch ein XDG-Datenpfad mit Leerzeichen, Prozent, Quotes,
  Dollar, Backtick und Backslash besteht. [Dolphin](logs/dolphin-x11.log),
  [Sonderpfad](logs/dolphin-special-paths.log),
  [Menüaufnahme](SCREENSHOTS/dolphin-context.png).
- **Wayland-Dialog PASS** unter Weston headless/pixman, nicht offscreen;
  [Log](logs/dialog-wayland.log), [Aufnahme](SCREENSHOTS/dialog-wayland.png).
  Weston ist keine Plasma-Sitzung und beweist kein AppImage-Verhalten.
- Alle Shellskripte einzeln mit `bash -n` geprüft. Python-Tests führen echte
  Pythonmodule aus. Die im Starter protokollierten Tests wurden unabhängig
  wiederholt; dessen frühere Ergebnisse werden nicht als eigene Belege verwendet.

## Fehler und Korrekturen während der Arbeit

Der unveränderte Port überschreibt beim Befüllen der Format-Combo die
ZIP-Vorauswahl durch ein zu früh ausgelöstes Signal. Der neue ZIP-Dialogtest
scheitert im [Baseline-Testlauf](logs/backend-baseline.log), besteht nach
Signalblockierung jedoch im Endlauf. Beim Engine-Upgrade waren die entfernte
MultiStream.cpp, der umbenannte WinDefs.h-Header und NT-Status-Typen im
Dateimanager anzupassen. Compilerfehler und die spätere erfolgreiche Reparatur
stehen in `build-port*.log`. Der zusätzliche Dialogharness benötigte seine
eigenen Interface-GUID-Definitionen; er linkt die tatsächlichen Dialogquellen.

Der Starter nutzte Unterstriche in Desktop-Aktionskennungen; diese sind durch
zulässige Bindestriche ersetzt. Der Standard-Validator meldet danach weiterhin
KDE-spezifische `Type=Service`-/`all/allfiles`-Erweiterungen. Diese Meldungen
werden im Dolphin-Log unverändert gezeigt, nicht unterdrückt oder als sauberer
Validator-Pass ausgegeben. Dolphin erkennt und startet die Menüs tatsächlich.

## Zusätzliche Qt-Kompatibilitätskorrektur

Der erste [GitHub-Actions-Lauf](https://github.com/ds23238/CodexFiles/actions/runs/43668158879)
fand auf Ubuntu 24.04 mit Qt 6.4 eine schon im ursprünglichen Port vorhandene
Überladung mit elf Argumenten für `QMetaObject::invokeMethod`; Qt 6.4 unterstützt
bei diesem String-Aufruf höchstens zehn. Der Aufruf des Speicherdialogs verwendet
jetzt einen blockierenden Funktor und bewahrt GUI-Thread sowie Lebensdauer der
Stack-Ausgabeparameter. [Ursprünglicher CI-Fehler](logs/ci-ubuntu-qt64-initial.log),
[lokaler Build der Korrektur](logs/qt-compat-build.log). Die vorherigen Clean-Build-
Logs beziehen sich auf den Stand vor dieser kleinen Kompatibilitätskorrektur;
der [erneute GitHub-Clean-Build](https://github.com/ds23238/CodexFiles/actions/runs/43668613728)
auf Quellcommit `216058c5291bdb13bd6e43efea51c50c7539edb4` hat den abschließenden
Stand erfolgreich gebaut. Auch native Tests, X11-Dialogmatrix und Wayland-Test
bestehen dort mit Qt6.4. [Bestätigte Schrittstatus](logs/ci-ubuntu-qt64-steps.json).

Der gesamte Workflow ist trotzdem **FAILURE**: Der anschließende Upload der
19 Belegdateien scheitert an der ausgeschöpften **GitHub-Actions-Artefaktquote**
des Kontos. [Originalmeldung](logs/ci-artifact-quota.log). Dieser Fehler wird
nicht durch Überspringen/Grünsetzen des Uploadschritts verdeckt. Bestehende
fremde Artefakte wurden nicht gelöscht. Die lokalen Originalbelege liegen
bereits als versionierte Dateien in dieser privaten Quellabgabe. Nachfolgende
reine Berichtsnachträge ändern den in CI geprüften Programmcode nicht.

Der Qt-Harness prüft jetzt außerdem den echten `IArchiveRequestMemoryUseCallback`
aus einem Worker-Thread: sichtbarer Speicherdialog, Abbrechen im GUI-Thread,
`E_ABORT` und Stop-Flag zurück im Worker, ohne Deadlock. Dieser zusätzliche
interaktive Test besteht unter X11 und Weston/Wayland und ergänzt die 50
Python-/Backend-Tests. Der vollständige Passwort-/Pause-/Fehlerdialogkatalog
bleibt trotzdem offen. Der Weston-Runner berücksichtigt beide Rendereroptionen
älterer/neuerer Weston-Versionen. Im Paketierungsentwurf entfällt eine unnötige
Abhängigkeit von `rg`; der komplette Paketierungsablauf bleibt ungeprüft.

## Vollständige Abnahmematrix

`OK` bedeutet die hier genannte Teilprüfung bestanden. `BLOCKED`/`NOT TESTED`
bleiben Release-Hindernisse. Gemischte Einträge sind bewusst nicht grün.

| ID | Status | Ergebnis / offene Abgrenzung |
|---|---|---|
| B01 | OK | Baseline und unabhängiger Clean-Build aller drei Zielprogramme |
| B02 | OK | echte Parserpfade a -ad, x -ad, t und h |
| B03 | OK | 7z-/ZIP-Roundtrips, Bytevergleich, unabhängiger ZIP-Leser |
| B04 | OK / NOT TESTED | Engine-Sondernamen und echte ungewöhnliche Installationspfade geprüft; nicht jede Auswahlvariante in Dolphin |
| B05 | OK / NOT TESTED | AES, Header und falsches Passwort automatisiert; sämtliche interaktiven Promptvarianten offen |
| B06 | OK | Volumes erzeugt, getestet und identisch wiederhergestellt |
| B07 | OK / NOT TESTED | Updates, Quick-Add-Kollision und Engine-Abbruch geprüft; interaktives Overwrite/Rollback nicht vollständig |
| U01 | OK | tatsächlicher zweispaltiger Qt-Dialog, echte Screenshots |
| U02 | OK / NOT TESTED | 16 skalierte Sprach-/Palettenvarianten, Fokusreihenfolge implementiert; vollständige manuelle Tastatur-/Breeze-Abnahme offen |
| U03 | OK / NOT TESTED | echte Extract-/Progressdialoge, Options/Cancel; Pause/Resume und alle Fehler-/Passwortdialoge nicht vollständig |
| D01 | OK / NOT TESTED | Untermenü in echtem Dolphin/KIO6.13; Zusammenführung beider MIME-Menüs und KF6.29/6.30 noch nicht vollständig geprüft |
| D02 | OK / NOT TESTED | echte einzelne ZIP-Menüaktion plus Engine-/Argumenttests; alle Datei-/Ordner-/Multiselect-/Archivvarianten als Dolphin-Klickpfade offen |
| D03 | BLOCKED | kbuildsycoca6 und ausführbare Menüs vorhanden; Standard-Validator beanstandet KDE-Erweiterungen, siehe Log |
| D04 | OK / Testprofil | tatsächliches Test-AppImage, normaler Dispatcher mit --selftest, idempotenter Zweitstart; vollständige Zieldistro offen |
| D05 | OK | tatsächliches Image umbenannt; stabile Kopie erzeugt und testet ZIP weiterhin |
| D06 | OK / Testprofil | tatsächliches Image entfernt eigene Integration und erhält fremdes Menü |
| D07 | OK / NOT TESTED | echter --exec-/--action-Pfad des Images geprüft; vollständige Dolphin-Klickmatrix mit Image noch offen |
| P01 | OK / Testumgebung | tatsächliche Image-GUI unter X11 und Weston/Wayland gestartet; kein vollständiger Plasma-Zieldistrotest |
| P02 | BLOCKED | vollständige frische Plasma6-Zieldistro nicht abgenommen |
| P03 | OK / NOT TESTED | Qt/Python gebündelt, Image-Installer und GUI geprüft; saubere Zieldistro offen |
| S01 | OK / NOT TESTED | vollständige 26.06-Engine integriert und Regressionstests bestanden; RAR-Korpus/weiterer Security-Review offen |
| S02 | OK / NOT TESTED | Quelllizenzen/Attribution mitgeliefert; endgültiger Bundle-Lizenzreview offen |
| R01 | OK | Quellabgabe b83f026 auf main per GitHub-API bestätigt; aktuelle Korrekturen in nachfolgenden Commits |
| R02 | BLOCKED / Testbuild | experimentelles AppImage direkt im Git; kein Produktionsrelease |
| R03 | OK | reproduzierbare Quellen, Tests, Logs, Screenshots und dieser Bericht |

KWin Wayland kann im eingeschränkten Container nicht ausgeführt werden:
`Operation not permitted`, Exit 126. Das installierte Binary trägt
`cap_sys_nice=ep`; die Containergrenze wurde nicht verändert oder umgangen.
[Reproduzierter Blocker](logs/plasma-blocker.log). Der alternative Weston-Lauf
prüft die Qt-Wayland-Funktion, erfüllt aber das vollständige Plasma-Gate nicht.

## Paketierung und nächste notwendige Abnahme

Das experimentelle Test-AppImage und seine SHA256 sind jetzt unter `test-builds/`
vorhanden. Es gibt weiterhin kein Produktions-Release-Asset und keine Signatur.
`docs/acceptance.json` hält die offenen Produktions-Gates maschinenlesbar fest;
der Standard-Builder verweigert die Erstellung regulärer Releasepakete.
Der ausdrückliche Testmodus ermöglicht nur den gekennzeichneten Kandidaten.

Auf geeigneter Plasma6-Zieldistro fehlen: vollständige interaktive Abnahme und
Menümatrix, Klärung/gezielte Validierung der KDE-Desktop-Erweiterungen, RAR-/weitere
Security-Regression, abschließender Bundle-Lizenzreview sowie die noch ausstehenden
AppImage-/Zieldistrotests (Kaltstart, Zweitstart, Verschieben, Rückbau, saubere Hostabhängigkeiten,
X11 und Wayland). Erst danach ist ein GitHub-Release zulässig.

## Linux-Ausbau

Neue Build-, ARM64-Emulations-, Paket- und Dolphin-Nachweise sind im
[Linux-Ausbaubericht](LINUX_EXPANSION_REPORT.md) getrennt dokumentiert.
Die bisherigen Belege bleiben historische Prüfungen ihres jeweiligen Quellstands.
