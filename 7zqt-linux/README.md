# 7-Zip Qt für Linux

Experimenteller Qt-Port mit originalem 7-Zip-Kern **26.06**. Die Anwendung ist von einer bestimmten Desktopumgebung unabhängig und nutzt X11 oder Wayland. Neben **Dolphin, Nautilus und Nemo** sind Adapter für **Thunar, Caja, PCManFM/PCManFM-Qt und COSMIC Files** implementiert; deren praktische Zielsystemprüfung steht noch aus. [Stand und Nachweise](docs/LINUX_EXPANSION_REPORT.md).

**[Aktuelle Test-AppImage](test-builds/README.md)** · **[Dialogprüfung mit Bildern](docs/DIALOG_AUDIT.md)** · **[Desktop-Unterstützung und Testgrenzen](docs/DESKTOP_SUPPORT.md)**

**[Linux-Ausbauplan](docs/LINUX_PLAN.md):** Code-/Buildbereinigung, breite Dateimanager-Integration einschließlich COSMIC und LXQt, ARM64 und Paketformate. Praktischer Testraum des Assistenten: Plasma/Dolphin; weitere Zielsystemprüfungen übernimmt der Nutzer. Geplante Unterstützung ist noch keine bestätigte Kompatibilität.

**[Referenzbilder und Screenshots](referenzbilder/README.md)**: originales 7-Zip unter Wine und Qt-Aufnahmen, gesammelt mit ZIP-Download.

## Linux-Ausbau: Build und Integration

- x86_64 und ARM64: Qt-Programme, entpackbare Archive und Debian-Pakete gebaut.
- ARM64-Dateimanager-Selbsttest und Archiv-Roundtrip unter QEMU erfolgreich;
  echte ARM64-Hardware und weitere Desktops prüft der Nutzer.
- Produktionsbuild ohne Testtreiber, reguläres `cmake --install`, optionale Tests.
- Pro Benutzer auswählbare/automatisch erkannte Dateimanager-Adapter;
  persönliche Thunar-/COSMIC-Aktionen bleiben erhalten.
- x86_64-AppImage gebaut; ARM64-AppImage benötigt eine passende native
  Bündelumgebung und wurde hier nicht erzeugt.

[Build- und Paketanleitung](docs/PACKAGING.md) ·
[Prüfliste für Zielsysteme](docs/TARGET_SYSTEM_CHECKLIST.md) ·
[Neue lokale Builds](test-builds/linux-expansion/README.md)

## Icon-Korrektur in UI5

Gemeinsames eingebettetes PNG-Fenstericon für Dateimanager und eigenständige Dialoge; Iconname und Desktop-Kennung sind `org.7zqt.linux`. Der Installer aktualisiert bestehende UI4-Installationen und installiert das passende Theme-Icon. [Prüfung und Grenzen](docs/WINDOW_ICONS.md).

## Änderungen in UI4

- Projektverzeichnis `7zqt-linux/`, verwaltete AppImage unter `${XDG_DATA_HOME:-~/.local/share}/7zqt/7zqt.AppImage`, Anwendungsstarter `org.7zqt.linux.desktop`.
- Migration der bisherigen Plasma-Installation nach Kennzeichnungs-/SHA256-Prüfung; fremde Menüdateien bleiben erhalten. Die alten Test-Downloads bleiben unter [`https://github.com/ds23238/CodexFiles/tree/26e44927f83a652cece38a14a5444e6c1680c84f/7zqt-plasma6/test-builds/`](https://github.com/ds23238/CodexFiles/tree/26e44927f83a652cece38a14a5444e6c1680c84f/7zqt-plasma6/test-builds/) erreichbar.
- Kontextmenüs für Dolphin, Nautilus und Nemo. Für Nautilus wird das Systempaket `nautilus-python` benötigt (oft `python3-nautilus` genannt); ein Hinweis erscheint beim Installieren unter GNOME. Ein laufender Nautilus muss danach neu gestartet werden. Der Installer beendet keine Dateimanager-Sitzung.
- Gemeinsame Sprachauswahl für Archivprogramm und 7zFM, ergänzte deutsche Qt-Texte und Qt-eigene Dialogübersetzung. Originale Sprachdateien bleiben enthalten; systematisch geprüft werden hier **Deutsch und Englisch**.
- 36 Ansichten einschließlich 7zFM, fünf Optionsseiten, Komprimieren/Entpacken, Passwort, Überschreiben, Speicherabfrage, Link, Aufteilen, Benchmark, Prüfsummen, Dateiauswahl und Rückfragen werden als echte Dialoge erfasst und gegen verbliebene englische Bedientexte geprüft.
- Native Wayland-Präferenz mit X11-Fallback, gemeinsame Desktop-Kennung und bereinigte Umgebung beim Start externer Anwendungen.

## Start und Installation

```bash
chmod +x 7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage
./7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage
# Ohne FUSE:
./7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage --appimage-extract-and-run
```

Außerhalb des verwalteten Ordners bietet die AppImage **Installieren und Download entfernen**, **Download behalten** oder **Abbrechen** an. Entfernt wird der Download erst nach Prüfung der installierten Kopie. Danach startet die verwaltete AppImage direkt.

```bash
./7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage --appimage-extract-and-run --7zqt-integration-status
./7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage --appimage-extract-and-run --7zqt-uninstall
```

## Quellaufbau

```bash
git clone --branch 7zqt-linux https://github.com/ds23238/CodexFiles.git
cd CodexFiles/7zqt-linux
sudo apt-get update
sudo apt-get install -y git build-essential cmake ninja-build pkg-config \
  qt6-base-dev qt6-base-dev-tools qt6-wayland qt6-svg-plugins qt6-translations-l10n \
  libgl1-mesa-dev python3 xvfb xauth xdotool desktop-file-utils \
  fonts-dejavu-core fonts-noto-cjk
BUILD_TESTING=ON bash scripts/build.sh
bash scripts/test.sh
bash tests/dialog-audit.sh work/build work/source work/audit
bash tests/dialog-matrix.sh work/build work/source work/evidence
```

Aus einem lokalen Build ohne AppImage:

```bash
python3 integration/install.py --install --binary "$PWD/work/build/CPP/7zip/UI/Qt/7zqt"
python3 integration/install.py --uninstall
```

`7zqt_fm` muss neben `7zqt` liegen. Dieser Modus benötigt Host-Python; die AppImage bündelt Python für ihre eigenen Archivaktionen. Nautilus lädt seine Erweiterung mit dem passenden Python/GObject des Systems.

Für die echten Nautilus-API-Tests zusätzlich `python3-gi`, `gir1.2-nautilus-4.0` und bei einer vollständigen Nautilus-Sitzung `python3-nautilus` installieren. Die Testmaschine kann neuere API-Versionen verwenden; die Erweiterung unterstützt Nautilus 4.1 und 4.0.

```bash
SEVENZIP_BUILD="$PWD/work/build" SEVENZIP_GI_TESTS=1 \
  python3 -m unittest discover -s tests -v
```

## Abnahme und Herkunft

**Keine Produktionsfreigabe:** Vollständige Sitzungsprüfungen der neuesten Plasma-, GNOME-, Hyprland- und Cinnamon-Versionen stehen weiterhin aus. Native X11-/Wayland-Tests, API-Prüfungen und eine simulierte Desktop-Umgebungsvariable ersetzen diese Abnahme nicht. Siehe [Testmatrix](docs/DESKTOP_SUPPORT.md) und `docs/acceptance.json`.

`packaging/build-appimage.sh` sperrt reguläre Veröffentlichungen bis zur vollständigen Abnahme. `--test-build` erstellt die ausdrücklich autorisierten experimentellen Testpakete. Die Quelldateien und Werkzeuge sind über `upstream.lock`, Patch und Tool-Prüfsummen fixiert. Qt-/APT-Pakete sind kein vollständig deterministischer Langzeit-Snapshot.

Grundlage: [MSteam/7zip-qt](https://github.com/MSteam/7zip-qt) und [offizielles 7-Zip 26.06](https://github.com/ip7z/7zip/releases/tag/26.06). Der Kern, Parser und die Archiv-Callbacks bleiben erhalten. [Lizenzhinweise](LICENSE_NOTICES.md), [Sicherheitsreview](docs/SECURITY.md) und historische [Buildbelege](docs/BUILD_REPORT.md).

## Späterer Fork-Import

[Verzeichnisplan und Importanleitung](docs/FORK_MIGRATION.md) sowie [vollständige vorbereitete Commit-Nachricht](docs/FORK_INITIAL_COMMIT_MESSAGE.txt). Der aktuelle Stand bleibt in CodexFiles; die Anleitung erstellt kein neues Repository und veröffentlicht keinen Release.
