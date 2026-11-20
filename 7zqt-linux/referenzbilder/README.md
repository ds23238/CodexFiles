# 7-Zip-Referenzbilder und Qt-Vergleichsaufnahmen

**[Alle Bilder als ZIP herunterladen](bilder.zip)** ·
[Originales 7-Zip](7zip-original/) · [Unser Qt-Port](qt-port/) ·
[Dateiliste und Herkunft](MANIFEST.json)

Die Sammlung enthält **130 unverändert kopierte Bilder** aus
`docs/SCREENSHOTS/`, Quellstand `4fab432`. Es wurden für diese Zusammenstellung
keine neuen Bilder erzeugt oder vorhandene Aufnahmen bearbeitet.

## Originales 7-Zip 26.06: sechs Referenzbilder

Diese Bilder zeigen das echte Windows-Programm, ausgeführt unter **Wine 10.0
auf Debian mit Xvfb und 100 % Skalierung**. Fensterrahmen und Schriftmetriken
entsprechen deshalb nicht zwingend einem nativen Windows-System. Es sind
Fensteraufnahmen, keine nachgebauten Oberflächen oder KI-generierten Bilder.

| Ansicht | Bild |
| --- | --- |
| Zum Archiv hinzufügen / Komprimieren | ![7-Zip: Hinzufügen](7zip-original/windows-add.png) |
| Entpacken | ![7-Zip: Entpacken](7zip-original/windows-extract.png) |
| Fortschritt | ![7-Zip: Fortschritt](7zip-original/windows-progress.png) |
| Dateimanager | ![7-Zip: Dateimanager](7zip-original/windows-fm.png) |
| Dateimanager-Optionen | ![7-Zip: Optionen](7zip-original/windows-fm-options.png) |
| CRC / Prüfsummen | ![7-Zip: CRC](7zip-original/windows-crc.png) |

Aufnahmegrundlage war der [offizielle Windows-Installer 26.06](https://github.com/ip7z/7zip/releases/download/26.06/7z2606-x64.exe),
SHA256 `9b697f65ecc2d9b0152f5ee96d72dde522a7827690349d9307935dacf40f42ec`.
Der ursprüngliche [UI-Vergleichsbericht](../docs/UI_REFERENCE_COMPARISON.md)
beschreibt die Aufnahmebedingungen und den Vergleich.

## Unser Qt-Port: 124 Vergleichs- und Testbilder

Der Unterordner `qt-port/` erhält die ursprünglichen Unterverzeichnisse und
Dateinamen. Die Bilder stammen aus unterschiedlichen Entwicklungsständen;
sie sind nicht alle Aufnahmen des neuesten Linux-Builds.

| Bereich | Inhalt |
| --- | --- |
| [ui2](qt-port/ui2/) | Vorher-/Nachher-Vergleich des Qt-Dateimanagers, Entpack- und Fortschrittsdialogs sowie AppImage-Fenster |
| [ui3](qt-port/ui3/) | Installer, Installationsentscheidungen und Komprimieren/Entpacken |
| [ui4/de](qt-port/ui4/de/) | Deutsche Dialogmatrix: Dateimanager, Optionen, Archive, Passwörter, Prüfsummen und weitere Dialoge |
| [ui4/en](qt-port/ui4/en/) | Englische Dialogmatrix |
| [ui4](qt-port/ui4/) | Zusätzlich Migration, Nemo-Menü, Installer und X11-/Wayland-Aufnahmen |
| [Übrige Aufnahmen](qt-port/) | Historische Skalierungs-/Theme-Varianten, Dolphin-Kontextmenüs und X11-/Wayland-Prüfungen |

Ein direkter Vergleich:

| Ansicht | Original unter Wine | Qt nach dem damaligen UI-Abgleich |
| --- | --- | --- |
| Entpacken | [Bild](7zip-original/windows-extract.png) | [Bild](qt-port/ui2/qt-after-extract.png) |
| Fortschritt | [Bild](7zip-original/windows-progress.png) | [Bild](qt-port/ui2/qt-after-progress.png) |
| Dateimanager | [Bild](7zip-original/windows-fm.png) | [Bild](qt-port/ui2/qt-after-fm.png) |

Das Manifest nennt für jedes Bild den ursprünglichen Repository-Pfad und seine
SHA256-Prüfsumme. Mit `sha256sum -c SHA256SUMS` lassen sich die entpackte Sammlung
beziehungsweise die Dateien dieses Ordners prüfen.

Das heruntergeladene ZIP kann separat mit `sha256sum -c bilder.zip.sha256`
geprüft werden; die [ZIP-Prüfsumme](bilder.zip.sha256) liegt daneben.
