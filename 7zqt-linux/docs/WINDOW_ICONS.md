# Fenster- und Taskleistenicons (UI5)

Nach dem Wechsel zur desktopneutralen Kennung fehlte unter Plasma das Taskleistenlogo. Reproduzierbar exportierte das eigenständige Archivprogramm `7zqt` kein `_NET_WM_ICON`, obwohl `_KDE_NET_WM_DESKTOP_FILE` bereits `org.7zqt.linux` war. Der bisherige FM hatte nur ein eigenes ICO am Hauptfenster; eigenständige Dialoge erbten kein Anwendungsicon.

Beide Programme setzen jetzt vor dem Erzeugen von Fenstern dieselbe Desktop-Kennung und dasselbe Anwendungsicon. Ein eingebettetes PNG funktioniert ohne installierte Theme-Icons oder SVG-/ICO-Plugins. Das Hauptfenster erbt dieses Icon. Desktop-Datei und Theme-Icon verwenden beide `org.7zqt.linux`; der bisherige `7zqt`-Iconname bleibt für bestehende Menüreferenzen erhalten. Der Installer prüft die Eigentumsmarkierung beider SVG-Dateien vor Änderungen und entfernt bei Deinstallation nur eigene Icons. Bestehende UI4-Installationen werden beim Installieren aktualisiert.

## Tatsächliche Prüfung

```bash
TMPDIR=/path/to/scratch bash tests/appimage-window-icons.sh IMAGE OUT
bash tests/appimage-gui.sh IMAGE BUILD/CPP/7zip/UI/Qt/plasma6_dialog_test OUT
bash tests/appimage-smoke.sh IMAGE
SEVENZIP_BUILD=BUILD SEVENZIP_GI_TESTS=1 QT_QPA_PLATFORM=offscreen python3 -m unittest discover -s tests -v
```

- **OK:** 73 Regressionstests, einschließlich Upgrade der UI4-Iconzuordnung, idempotenter Installation, Eigentumsprüfung und Deinstallation.
- **OK:** Echte AppImage, X11: Dateimanager, Installer, Kompressionsdialog exportieren vollständige nichttransparente ARGB-Iconpixel und passende Desktop-Kennung. Prüfung mit isoliertem Benutzerprofil und leerem Host-Datenpfad. [Log](logs/ui5-window-icons.log).
- **OK:** Derselbe Test mit der bisherigen UI4 schlägt am Installer fehl: `installer exports no window icon`. [Negativkontrolle](logs/ui5-icon-negative-control.log).
- **OK:** Echte AppImage unter X11 und Weston/Wayland sowie Installation, zweiter Start, verschobener Download und Deinstallation. [GUI-Log](logs/ui5-image-gui.log), [Lebenszyklus](logs/ui5-image-lifecycle.log), [73 Tests](logs/ui5-tests.log).
- **NOT TESTED:** Sichtbares Taskleistenlogo in einer vollständigen Plasma-Sitzung, neueste GNOME-/Hyprland-/Cinnamon-Sitzungen. Der Export der Iconpixel und die Desktop-Zuordnung sind geprüft; eine vollständige Plasma-Sitzungsabnahme ist hier weiterhin offen.
- **BLOCKED:** Produktionsfreigabe. UI5 ist eine experimentelle Test-AppImage.

Die UI4-Dialoggalerie bleibt ein Nachweis der dort geprüften Übersetzungen. Für UI5 wurden die unveränderten Übersetzungen nicht nochmals vollständig fotografiert.
