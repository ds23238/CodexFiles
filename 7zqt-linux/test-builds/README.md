**[Neue Builds zum Linux-Ausbau: x86_64 und ARM64](linux-expansion/README.md)** · [Prüfbericht](../docs/LINUX_EXPANSION_REPORT.md)

# UI5-Test-AppImage: Fenster- und Taskleisten-Icon

**[7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage](7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage)**

Größe: 49,424,888 Bytes. SHA256:

```text
9a7d9e6536ba2ae64f86d0904d996cf829f552df9153de72966976c9ba0a03b6
```

```bash
chmod +x 7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage
./7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage
# Ohne FUSE:
./7zqt-linux-26.06-ui5-icon-test-x86_64.AppImage --appimage-extract-and-run
```

Die Installation aktualisiert die verwaltete AppImage und Desktop-/Icon-Dateien. Ein eingebettetes PNG liefert auch ohne verfügbares Host-Icon-Theme Fenstericons. App-ID, Desktop-Datei und neues Theme-Icon heißen gemeinsam `org.7zqt.linux`.

**OK:** 73 Regressionstests einschließlich UI4-Iconmigration/Fremddateischutz; tatsächliche Fenstericon-Pixel und Desktop-Zuordnung für Dateimanager, Installer und Kompressionsdialog aus dieser AppImage; X11 und Weston/Wayland; Installation, wiederholter Start, Verschieben des Downloads und Deinstallation. Der Icon-Test weist den fehlenden Installer-Iconexport in der bisherigen UI4 nach.

**NOT TESTED:** Die sichtbare Taskleiste einer vollständigen Plasma-Sitzung und vollständige aktuelle GNOME-/Hyprland-/Cinnamon-Sitzungen. Die geprüften Icon-/Desktop-Schnittstellen ersetzen diese Sitzungsprüfung nicht. [Details](../docs/WINDOW_ICONS.md).

**BLOCKED:** Produktionsfreigabe bleibt offen; experimenteller Testbuild.

---

## Bisherige UI4-Test-AppImage: Linux-Desktops und Übersetzungen

**[7zqt-linux-26.06-ui4-desktop-test-x86_64.AppImage](7zqt-linux-26.06-ui4-desktop-test-x86_64.AppImage)**

Größe: 49,420,792 Bytes. SHA256:

```text
c552b97ec0e1167a95585124743e037e2eb5f22a83ff6f3a1dc3d41627d0721c
```

In GitHub „Download raw file“ verwenden. Danach:

```bash
chmod +x 7zqt-linux-26.06-ui4-desktop-test-x86_64.AppImage
./7zqt-linux-26.06-ui4-desktop-test-x86_64.AppImage
# Ohne FUSE:
./7zqt-linux-26.06-ui4-desktop-test-x86_64.AppImage --appimage-extract-and-run
```

Diese Version korrigiert die noch englischen Bedienungstexte und migriert die bisherige Plasma-spezifische Installation auf die neutralen Linux-Pfade. [36 Ansichten pro Sprache direkt aus dieser AppImage](../docs/DIALOG_AUDIT.md), [Desktop-Unterstützung](../docs/DESKTOP_SUPPORT.md).

**OK:** 71 Regressionstests einschließlich echter Nautilus-GObject-Aktivierung und sicherer Migration, 13 Archivtests über diese Datei, 36 tatsächliche Ansichten jeweils Deutsch/Englisch mit gebündelten Übersetzungen, 16 Skalierungs-/Theme-/Sprachvarianten, Sprachstart und Host-Prozessumgebung, fünf echte Installer-Fälle, tatsächlicher Upgrade von UI3, X11 und Weston/Wayland. Eine sichtbare Nemo-Menüaktion mit Apostroph und Prozent im Dateinamen erzeugte ein echtes ZIP.

**NOT TESTED:** Vollständige aktuelle GNOME-51-, Hyprland-0.57.2-, Cinnamon-6.8- und Plasma-Sitzungen. Die implementierten Schnittstellen und tatsächlich getesteten älteren Dateimanager-Versionen sind in der [Testmatrix](../docs/DESKTOP_SUPPORT.md) getrennt aufgeführt.

**BLOCKED:** Produktionsfreigabe bleibt offen. Dies ist die ausdrücklich angeforderte experimentelle Testversion.

## Speicherort und Rückbau

Beim Start außerhalb von `${XDG_DATA_HOME:-~/.local/share}/7zqt/7zqt.AppImage` erscheint der Installer. **Installieren und Download entfernen** prüft die Zielkopie und entfernt anschließend den Download; **Download behalten** behält die Ausgangsdatei; **Abbrechen** installiert nichts. Danach läuft die verwaltete Imagekopie.

```bash
./7zqt-linux-26.06-ui4-desktop-test-x86_64.AppImage --appimage-extract-and-run --7zqt-integration-status
./7zqt-linux-26.06-ui4-desktop-test-x86_64.AppImage --appimage-extract-and-run --7zqt-uninstall
```

Für die direkte Nautilus-Kontextmenü-Erweiterung ist `nautilus-python` / `python3-nautilus` nötig. Der Installer weist unter GNOME darauf hin und beendet keine laufende Dateimanager-Sitzung. Die App selbst benötigt diese optionale Erweiterung nicht.

Die bisherigen Testdateien bleiben unter [7zqt-plasma6/test-builds](https://github.com/ds23238/CodexFiles/tree/26e44927f83a652cece38a14a5444e6c1680c84f/7zqt-plasma6/test-builds/) erhalten. Die neue Datei wurde nach dem unveränderten `--test-build`-Ablauf um den Buildnamen `ui4-desktop-test` ergänzt.
