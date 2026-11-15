Aktuelle experimentelle Testversion: [UI3 – Installer und deutsche Oberfläche](test-builds/README.md). [Änderungen und Prüfbelege](docs/UI3_INSTALLER_AND_LANGUAGE.md).

# 7-Zip Qt für KDE Plasma 6

**Status: experimentelles Test-AppImage vorhanden, keine Produktionsfreigabe.**

Auf ausdrücklichen Wunsch liegt ein [Test-AppImage](test-builds/) direkt im Git-
Repository. Download, Prüfsumme, Start und Testumfang: [Testanleitung](test-builds/README.md).
Die ursprüngliche Release-Sperre bleibt für eine Produktionsfreigabe bestehen;
der neue Modus `--test-build` erlaubt ausdrücklich gekennzeichnete Testpakete.
Der integrierte 7-Zip-Kern ist auf **26.06** aktualisiert. `7zqt`, `7zqt_fm`
und `7zz` bauen unter Debian 13 / Qt 6.8.2. Der Windows-nahe zweispaltige
Komprimierungsdialog und die nutzerlokale Dolphin-Integration sind implementiert.
Verbindliche Einzelergebnisse, offene Gates und echte Screenshots:
[BUILD_REPORT](docs/BUILD_REPORT.md), [Sicherheitsreview](docs/SECURITY.md).

## Was implementiert ist

- Originaler C++-Engine-/Callback-Pfad; keine Simulation und kein fremdes CLI
  als Ersatz. Layout mit Archivpfad oben, Komprimierung links, Update/Optionen/
  Verschlüsselung rechts; Scrollbereich für kleine Bildschirme und hohe DPI.
- 7z/ZIP, Passwort/AES-256, verschlüsselte Dateinamen, Teilarchive, Updates,
  Fortschritt, Hashes; vorhandene Dateimanagerfunktionen bleiben erhalten.
- Dolphin-Aktionen: Hinzufügen mit Dialog, direkt 7z/ZIP, Archiv öffnen,
  Entpackdialog, hier/in eigenen Ordner entpacken, Archivtest sowie
  CRC32/SHA1/SHA256/BLAKE2sp. Menütexte sind statisch, nicht dynamisch benannt.
- Installer mit atomaren Dateien, Konfliktprüfung, Sperre gegen parallele
  eigene Aufrufe, Schutz fremder Dateien und Rückbau. Dateiauswahl wird ohne
  Shell übergeben; Wildcards bleiben Literal, kein automatisches `-y`.
- AppRun-Erststartlogik und stabile AppImage-Kopie sind durch isolierte
  Dispatcher-/Installer-Tests abgedeckt. **Diese Tests verwenden ein Shell-Stub,
  kein echtes AppImage.** Der Paketierungsentwurf bündelt Python und führt
  Menüaktionen über das Image aus, statt Host-Python vorauszusetzen.

## Reproduzierbarer Quellaufbau

```bash
git clone https://github.com/ds23238/CodexFiles.git
cd CodexFiles/7zqt-plasma6
# Debian 13 / Ubuntu, passende Pakete für andere Distributionen verwenden:
sudo apt-get update
sudo apt-get install -y git build-essential cmake ninja-build pkg-config \
  qt6-base-dev qt6-base-dev-tools qt6-wayland qt6-svg-plugins qt6-translations-l10n libgl1-mesa-dev python3 \
  xvfb xauth xdotool desktop-file-utils fonts-dejavu-core fonts-noto-cjk
bash scripts/build.sh
bash scripts/test.sh
```

`upstream.lock` fixiert den Qt-Port und die offizielle Engine. Der SHA256-geprüfte
Patch enthält die vollständigen Änderungen. `bootstrap.sh` setzt keinen
bestehenden fremden Arbeitsbaum zurück und verweigert abweichende Quellstände.
Standardpfade sind `work/source` und `work/build`; alternativ:

```bash
bash scripts/build.sh /pfad/zur/quellkopie /pfad/zum/build
bash scripts/test.sh /pfad/zum/build
bash tests/dialog-matrix.sh work/build work/source work/evidence
bash tests/dialog-wayland.sh work/build work/evidence  # benötigt Weston
```

`packaging/Dockerfile.test` beschreibt die isolierte Debian-/Qt-/KDE-Umgebung.
Der CI-Workflow an der Repositorywurzel prüft native Builds/Tests und lädt
Belege als Workflow-Artefakte hoch. Er veröffentlicht keinen Release.
Paketstände der verwendeten Testmaschine sind im Buildreport protokolliert;
APT-Pakete sind keine vollständig deterministische Langzeit-Snapshot-Toolchain.

## Dolphin aus einem lokalen Build

Auf einem **Plasma-6-Rechner**, ohne sudo:

```bash
python3 integration/install.py --install --binary "$PWD/work/build/CPP/7zip/UI/Qt/7zqt"
# Explizite Alternative bei problematischer Untermenüdarstellung:
python3 integration/install.py --install --binary "$PWD/work/build/CPP/7zip/UI/Qt/7zqt" --flat-menu
# Zurück zum Untermenü:
python3 integration/install.py --install --binary "$PWD/work/build/CPP/7zip/UI/Qt/7zqt" --submenu
# Rückbau:
python3 integration/install.py --uninstall
```

`7zqt_fm` muss neben `7zqt` liegen. Dieser **Quellbuild-Modus** benötigt Python3
auf dem Host; das geplante AppImage enthält einen eigenen Interpreter.
Menüs liegen unter `${XDG_DATA_HOME:-~/.local/share}/kio/servicemenus/`.
Die Installer verändern keine fremden Menüdateien. Wenn eine eigene Imagekopie
nachträglich verändert wurde, verweigert der Installer deren Überschreiben oder
Löschen; der Konflikt muss zunächst ausdrücklich aufgelöst werden.

Lokale Dateien/Ordner und Mehrfachauswahl mit gemeinsamen Unterordnern werden
unterstützt. Auswahlen über unterschiedliche Wurzelordner werden mit Meldung
abgelehnt. Nichtlokale Protokolle werden nicht heruntergeladen. Quick-Add wählt
bei bestehenden Archiven einen freien Namen, anstatt sie still zu aktualisieren.
Deinstallation entfernt nur unverändert erkannte eigene Dateien; ein leerer
Statusordner mit Sperrdatei darf zurückbleiben.

## Paketierung und Freigabe

**Produktionsfreigabe weiterhin blockiert.** Ohne `--test-build` prüft `packaging/build-appimage.sh` zuerst
`docs/acceptance.json` und den dazugehörigen Quellhash. Fehlende/negative
Desktop-, Sicherheits- oder Lizenzbelege stoppen vor Tooldownload und
Imageerstellung. Die dokumentierten offenen Gates nicht durch Umetikettieren
von Testergebnissen umgehen.

Nach vollständiger nativer Abnahme kann der Paketierungsentwurf einen Kandidaten
mit `7zqt`, `7zqt_fm`, `7zz`, Sprachdateien, Python und Qt-Plugins herstellen.
Der Ablauf wurde inzwischen als ausdrücklich angeforderter experimenteller Testbuild ausgeführt; siehe Testanleitung. Tool-URLs/Hashes stehen
in `packaging/tools.lock.json`; mutable Download-URLs werden nur mit passendem
festgelegtem SHA256 akzeptiert. Der Entwurf nutzt `--appimage-extract-and-run`
für die Buildwerkzeuge, damit FUSE dabei nicht vorausgesetzt wird.

Vor einem Release zusätzlich echte AppImage-Kaltstarts, idempotenten Zweitstart,
Download-Verschieben, alle Menüaktionen, Deinstallation, X11/Wayland und eine
frische Plasma-6-Zieldistro prüfen. Qt/Python-Bundling, Laufzeitabhängigkeiten,
Lizenzen/Quellenangebote und glibc-Kompatibilität gehören zur Paketabnahme.

SFX, Windows-Shared-File-Option und NTFS-ACLs sind unter Linux nicht freigegeben.
Es gibt keinen Produktionsrelease. Die Prüfsumme des experimentellen Images liegt unter `test-builds/SHA256SUMS`.

## Herkunft

[MSteam/7zip-qt](https://github.com/MSteam/7zip-qt),
[offizielles 7-Zip](https://github.com/ip7z/7zip/releases/tag/26.06),
[KDE Service Menus](https://develop.kde.org/docs/apps/dolphin/service-menus/).
Siehe [Lizenzhinweise](LICENSE_NOTICES.md) und `LICENSES/`.
