# Build, Installation und lokale Pakete

Die Anwendung nutzt Qt6 Widgets (mindestens 6.4), CMake ab 3.24 und einen
C/C++-Compiler. Der Linux-Ressourcenbaum bleibt neben dem fixierten
Upstream-Quellbaum erhalten. `bootstrap.sh` prüft beide Patch-Prüfsummen;
der historische Engine-Patch bleibt unverändert.

## Nativer Build

Debian 13 als hier verwendete Buildbasis:

```bash
sudo apt-get install build-essential cmake ninja-build git python3 \
  qt6-base-dev qt6-base-dev-tools qt6-translations-l10n qt6-wayland
bash scripts/build.sh
```

Standardmäßig werden nur `7zz`, `7zqt` und `7zqt_fm` gebaut.
Der externe Dialog-Testtreiber wird ausdrücklich angefordert:

```bash
BUILD_TESTING=ON bash scripts/build.sh
# Weitere Testvoraussetzungen: xvfb xauth xdotool desktop-file-utils;
# für die optionalen Nautilus-API-Tests python3-gi gir1.2-nautilus-4.0.
bash scripts/test.sh
```

CMake direkt, mit Produktionsinstallation:

```bash
cmake -S work/source -B work/build -G Ninja \
  -DSEVENZIP_LINUX_RESOURCES="$PWD" -DBUILD_TESTING=OFF
cmake --build work/build --target 7zz 7zqt 7zqt_fm
DESTDIR="$PWD/work/stage" cmake --install work/build --prefix /usr
```

`BUILD_QT_GUI=OFF` erlaubt weiterhin einen reinen CLI-Build ohne Qt.
Ein aktivierter GUI-Build mit fehlendem Qt bricht verständlich ab, anstatt
stillschweigend nur ein Kommandozeilenprogramm zu erzeugen.
Die Sprachdateien liegen bei einer Installation unter `share/7zqt/Lang`;
Builds und AppImages können weiterhin ihr benachbartes `Lang` verwenden.

## ARM64 unter einem x86_64-Debian bauen

Host-Werkzeuge und Zielbibliotheken müssen zur gleichen Qt-Version passen.
In einer separaten Debian-13-Umgebung, beispielsweise einem Container:

```bash
sudo dpkg --add-architecture arm64
sudo apt-get update
sudo apt-get install build-essential cmake ninja-build git python3 \
  qt6-base-dev qt6-base-dev-tools g++-aarch64-linux-gnu \
  qt6-base-dev:arm64 libgl-dev:arm64
bash scripts/build.sh work/source work/build-arm64 \
  -DCMAKE_TOOLCHAIN_FILE="$PWD/cmake/linux-arm64.cmake"
```

Die mitgelieferte Toolchain ist für Debian-Multiarch mit x86_64-Host vorgesehen.
Für andere Toolchains/Sysroots wird eine passende CMake-Toolchain übergeben;
der Anwendungscode bleibt gemeinsam. Auf einem ARM64-Rechner kann stattdessen
normal nativ gebaut werden. Ein Cross-Build allein bestätigt keine native
ARM64-Desktopfunktion. Die tatsächliche Zielhardwareprüfung übernimmt der Nutzer.

## Entpackbares Archiv und Debian-Paket

```bash
bash packaging/build-native.sh work/build tar
bash packaging/build-native.sh work/build deb
bash packaging/build-native.sh work/build-arm64 tar
bash packaging/build-native.sh work/build-arm64 deb
```

Für DEB werden `dpkg-dev`, die passenden installierten Zielbibliotheken samt
Paketmetadaten und `readelf` benötigt. Abhängigkeiten werden aus den tatsächlichen
ELF-Dateien ermittelt. Die Architektur wird nicht aus dem Buildhost abgeleitet.
`VERSION` und Ausgabeverzeichnis sind konfigurierbar. Vorhandene Artefakte werden
nicht überschrieben; Pakete werden lokal erzeugt und nicht veröffentlicht.

Das `.tar.xz` enthält eine `usr/`-Struktur. Nach Entpacken kann etwa
`./usr/bin/7zqt_fm` gestartet werden, sofern die dokumentierten Qt-/Systembibliotheken
vorhanden sind. Es ist kein selbstversorgendes Bundle und keine universelle
Linux-Kompatibilitätszusage.

Im Debian-Paket heißt die mitgelieferte CLI `7zqt-cli`, um `/usr/bin/7zz` aus dem
offiziellen Debian-Paket `7zip` nicht zu überschreiben. Die GUI-Programme bleiben
`7zqt` und `7zqt_fm`. Im Buildbaum und entpackbaren Archiv bleibt der Name `7zz`.

```bash
sudo apt install ./dist/sevenzip-qt_26.06+linux1_amd64.deb
7zqt-integrate --install
7zqt-integrate --status
7zqt-integrate --uninstall
sudo apt remove sevenzip-qt
```

`7zqt-integrate` installiert ausdrücklich pro Benutzer Dateimanager-Aktionen.
Die Paketinstallation verändert keine persönlichen Thunar-/COSMIC-Einstellungen.
Vor Paketentfernung sollte der Benutzer seine Aktionen mit `--uninstall`
entfernen; das Systempaket löscht keine fremden Benutzerprofile.
Das Paket enthält bislang keine eigene Update-Paketquelle.

## Dateimanager auswählen

```bash
7zqt-integrate --install --file-managers auto
7zqt-integrate --install --file-managers dolphin,thunar,pcmanfm-qt
7zqt-integrate --install --file-managers caja,cosmic
```

`auto` erkennt installierte Programme über den Host-PATH, unabhängig vom
Desktopnamen. `all` richtet bewusst alle Adapter ein, auch für noch nicht
installierte Dateimanager. PCManFM und PCManFM-Qt lesen dieselben DES-EMA-Dateien,
bleiben aber getrennte Erkennungsziele. Erneutes Installieren ergänzt/aktualisiert
gewählte Adapter; ein schmalerer Aufruf entfernt frühere Adapter nicht automatisch.
Dafür bei Bedarf erst `--uninstall` und dann die gewünschte Auswahl installieren.

Nautilus benötigt `nautilus-python`/`python3-nautilus`, Caja `python3-caja` mit
passendem System-PyGObject. Diese Module werden nicht aus einer gebündelten
Qt-/Python-Laufzeit in den Dateimanager injiziert. Dateimanager bei Bedarf selbst
neu starten, damit neue Aktionen geladen werden; der Installer beendet sie nicht.

Thunar nutzt seine gemeinsame `uca.xml`. COSMIC Files nutzt den Schlüssel
`context_actions` unter `cosmic/com.system76.CosmicFiles/v1` und setzt eine
Version mit dieser Schnittstelle voraus. Eigene Einträge werden anhand eines
separaten Belegs erkannt; persönliche Aktionen bleiben erhalten. Werden eigene
Einträge manuell verändert oder gelöscht, verweigert der Installer die automatische
Ersetzung/Entfernung, statt diese Änderungen zu verwerfen. Gleichzeitige Änderungen
in einer geöffneten Einstellungsansicht sollten vermieden werden.

COSMICs geprüftes Aktionsschema kennt nur Any/Files/Folders und keinen MIME-Filter:
Archivaktionen werden daher für Dateien allgemein angeboten. Der Archivkern
meldet ungeeignete Eingaben. Thunar filtert Archivaktionen anhand gängiger
Dateinamensmuster; die übrigen Adapter nutzen MIME-Typen. Die statischen
Thunar-/COSMIC-Aktionsnamen sind zunächst Englisch, PCManFM/Caja unterstützen
wie die vorhandenen Adapter Deutsch und Englisch. Dialoge nutzen die gemeinsame
Spracheinstellung.

## AppImage

Die vorhandenen AppImages bleiben verfügbar. Die AppRun-Laufzeit wird von festen
x86_64-Bibliothekspfaden gelöst. Zusätzliche Architekturwerkzeuge und tatsächliche
ARM64-Bündeltests sind unabhängig vom erfolgreichen ARM64-Programm-/DEB-Build.
Ein ARM64-Programm wird nicht mit x86_64-Python oder x86_64-Qt zu einem Image gemischt.
Bestehende historische Namen und Veröffentlichungssperren bleiben erhalten;
es gibt keine neue zusätzliche Buildkennzeichnung.

Beim Wechsel von einer verwalteten AppImage zu einem nativen Paket zuerst deren
benutzerspezifische Integration ausdrücklich deinstallieren, danach das neue
Paket installieren und `7zqt-integrate --install` aufrufen. Ein bestehender
AppImage-Starter im Benutzerprofil kann sonst den systemweiten Starter überlagern.
Fremde oder veränderte Dateien werden dabei weiterhin nicht automatisch entfernt.

PCManFM-Aktionen übergeben `%U`, damit die Bridge entfernte URLs zuverlässig
erkennen und ablehnen kann. Thunar blendet seine benutzerdefinierten Aktionen
laut geprüftem Quellcode bei nichtlokalen Auswahlen aus.
