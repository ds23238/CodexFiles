Neuere Builds: [7-Zip Qt für Linux](../../7zqt-linux/test-builds/).

# UI3: Installer und deutsche Oberfläche

Aktuelle Testversion: [7zqt-plasma6-26.06-ui3-installer-test-x86_64.AppImage](7zqt-plasma6-26.06-ui3-installer-test-x86_64.AppImage)

Größe: 49,375,736 Bytes. SHA256:

```text
7412d798ea3f0b97ceb30dbac3c55c023254b7ad703fa46edb5d47172b80acee
```

Aus einem Download- oder anderen Ordner gestartet, bietet diese Version **Installieren und Download entfernen**, **Download behalten** oder **Abbrechen** an. Nach erfolgreicher Installation läuft die verwaltete AppImage. Bei der ersten Auswahl bleibt nach SHA256-Prüfung nur die installierte Datei übrig.

Die Sprachwahl ist für 7zFM und die Archivdialoge vereinheitlicht. Deutsche Qt-Texte, Tooltips, Optionen, Dateidialoge, Spaltenüberschriften und Eigenschaftsnamen wurden ergänzt. [Details und Prüfbelege](../../7zqt-linux/docs/UI3_INSTALLER_AND_LANGUAGE.md).

```bash
chmod +x 7zqt-plasma6-26.06-ui3-installer-test-x86_64.AppImage
./7zqt-plasma6-26.06-ui3-installer-test-x86_64.AppImage
# Ohne FUSE:
./7zqt-plasma6-26.06-ui3-installer-test-x86_64.AppImage --appimage-extract-and-run
```

**OK:** 59 Regressionstests, 16 Dialogvarianten, 13 Archivtests über diese Datei; echte Installer-Auswahl samt Entfernen/Behalten/Abbrechen und Start aus dem verwalteten Speicherort; X11, Weston/Wayland, Verschieben und Deinstallation.

**BLOCKED:** Produktionsfreigabe und vollständige Plasma-/Dolphin-Abnahme bleiben offen. Experimentelle Testversion. Die vorherigen Dateien unten bleiben als Vergleich erhalten.

---

# Aktualisierte UI2-Testversion

Neue Datei: [7zqt-plasma6-26.06-ui2-experimental-test-x86_64.AppImage](7zqt-plasma6-26.06-ui2-experimental-test-x86_64.AppImage)  
Größe: 47,991,288 Bytes  
SHA256: `3da26b22f5d6f8692f051d70d26233e43981947229ac8057492a8b3df05ffa94`

Enthält den [UI-Abgleich mit der Windows-Referenz](../../7zqt-linux/docs/UI_REFERENCE_COMPARISON.md), einschließlich 7zFM. Experimentelle Testversion; keine Produktionsfreigabe. Die vorherige Testdatei unten bleibt als Vergleich erhalten.

```bash
chmod +x 7zqt-plasma6-26.06-ui2-experimental-test-x86_64.AppImage
./7zqt-plasma6-26.06-ui2-experimental-test-x86_64.AppImage
# Bei fehlendem FUSE:
./7zqt-plasma6-26.06-ui2-experimental-test-x86_64.AppImage --appimage-extract-and-run
```

**OK:** 13 Archivtests über diese neue Datei; Erst-/Zweitstart, Verschieben und Deinstallation; tatsächliche Fenster unter X11 und Weston/Wayland. Native Tests: 51 Regressionen und 16 Dialogvarianten. Protokolle: `docs/logs/ui2-*.log`. Installer-Verhalten unverändert.

---

# Experimentelles Test-AppImage – x86_64

Auf ausdrücklichen Wunsch des Auftraggebers als **zu testende Version** gebaut
und direkt im privaten Repository abgelegt. **Keine Produktionsfreigabe.**

Datei: [7zqt-plasma6-26.06-experimental-test-x86_64.AppImage](7zqt-plasma6-26.06-experimental-test-x86_64.AppImage)  
Größe: 47,991,288 Bytes (45.8 MiB)  
SHA256: `c91dc4835c188079d5aac0039082ef89c070f500a9ee559fab8973283c99c3f4`

In GitHub die Datei öffnen und „Download raw file“ verwenden. Danach:

```bash
chmod +x 7zqt-plasma6-26.06-experimental-test-x86_64.AppImage
sha256sum -c SHA256SUMS
./7zqt-plasma6-26.06-experimental-test-x86_64.AppImage
```

Falls FUSE fehlt:

```bash
./7zqt-plasma6-26.06-experimental-test-x86_64.AppImage --appimage-extract-and-run
```

Der normale Erststart installiert die Dolphin-Menüs benutzerlokal und legt eine
stabile eigene Imagekopie ab. **Entfernen der Integration:**

```bash
./7zqt-plasma6-26.06-experimental-test-x86_64.AppImage --7zqt-uninstall
# Ohne FUSE:
./7zqt-plasma6-26.06-experimental-test-x86_64.AppImage --appimage-extract-and-run --7zqt-uninstall
```

## Tatsächlich geprüft

- 13 echte Archivtests über genau diese AppImage-Datei: 7z/ZIP, Verschlüsselung,
  falsches Passwort, Volumes, Update, Abbruch, Hashes, Unicode/Sondernamen,
  Literal-Wildcards, kaputte Archive, Traversal und Symlinks.
- Echter Erststart im frischen Testprofil mit gebündeltem Python, unveränderter
  Zweitstart, stabile Kopie nach Verschieben des Downloads, ZIP-Aktion und
  Deinstallation bei erhaltenem fremdem Menü.
- Sichtbares Dateimanagerfenster unter X11 und tatsächliches gerendertes
  Wayland-Fenster unter Weston. Screenshots und Logs unter `docs/`.
- FUSE-freier Ausführungspfad benutzt; echtes FUSE-Mounting hier nicht geprüft.

## Grenzen des Tests

Gebaut auf Debian 13 x86_64, Qt 6.8.2, glibc 2.41; Laufzeitkompatibilität mit
älteren Distributionen ist nicht zugesichert. Qt, Python, benötigte Bibliotheken
und Wayland-/XCB-Plugins sind gebündelt. Lizenztexte und Paketquellen-/Versionen
liegen im Image unter `usr/share/7zqt-plasma6/`.

Die vollständige Plasma6-Zieldistro-/Dolphin-Menümatrix und Produktionsabnahme
stehen weiterhin aus. Weston ohne Eingabegerät unterstützt den Clipboard-Teil
des vorhandenen FM-Selbsttests nicht; deshalb wird die Wayland-GUI dort durch
einen echten Fenster-/Screenshotlauf geprüft. Diese Einschränkung ist
protokolliert und nicht durch einen fälschlichen Selbsttest-Pass verdeckt.

Der Download enthält keine Produktionsfreigabe und wurde nicht als Release
publiziert. Der explizite Testbuild-Befehl lautet:

```bash
QMAKE=/usr/bin/qmake6 bash packaging/build-appimage.sh --test-build /pfad/zu/source /pfad/zu/build /pfad/zu/output
```

Ohne `--test-build` bleibt die bisherige Abnahmesperre aktiv. Die neue
Test-Anweisung erlaubt diesen Kandidaten trotz offener Produktions-Gates.
