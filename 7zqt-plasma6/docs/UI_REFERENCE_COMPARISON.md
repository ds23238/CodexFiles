# UI-Abgleich mit 7-Zip 26.06

Offizielle Windows-Referenz: https://github.com/ip7z/7zip/releases/download/26.06/7z2606-x64.exe

SHA256: `9b697f65ecc2d9b0152f5ee96d72dde522a7827690349d9307935dacf40f42ec`.
Ausgeführt mit Debian Wine 10.0 (64 Bit), Xvfb, 100 % Skalierung. Alle Bilder sind echte Fensteraufnahmen. Wine-Fensterdekoration und Schriftmetriken sind keine Referenz für natives Windows-Rendering.

| Dialog | Windows unter Wine | Qt vorher | Qt aktualisiert |
|---|---|---|---|
| Entpacken | [Referenz](SCREENSHOTS/ui2/windows-extract.png) | [Vorher](SCREENSHOTS/ui2/qt-before-extract.png) | [Nachher](SCREENSHOTS/ui2/qt-after-extract.png) |
| Fortschritt | [Referenz](SCREENSHOTS/ui2/windows-progress.png) | [Vorher](SCREENSHOTS/ui2/qt-before-progress.png) | [Nachher](SCREENSHOTS/ui2/qt-after-progress.png) |
| 7zFM | [Referenz](SCREENSHOTS/ui2/windows-fm.png) | [Vorher](SCREENSHOTS/ui2/qt-before-fm.png) | [Nachher](SCREENSHOTS/ui2/qt-after-fm.png) |

Zusätzlich aufgenommen: [Hinzufügen](SCREENSHOTS/ui2/windows-add.png), [CRC](SCREENSHOTS/ui2/windows-crc.png), [7zFM-Optionen](SCREENSHOTS/ui2/windows-fm-options.png).

## Änderungen

- Entpacken: Ziel über volle Breite, Pfad-/Überschreiboptionen links, Passwort und Sicherheit rechts; Unterordnersteuerung und Hilfe. Bestehende Werteübergabe bleibt erhalten.
- Fortschritt: Messwerte wie im Original oben angeordnet, Status und Dateiname vor dem Balken. Eine leere Fehlerliste wird ausgeblendet; echte Diagnosen blenden sie wieder ein.
- 7zFM: Ein Panel als Standard in frischen Profilen, entsprechend dem Original. Gespeicherte Panel-Einstellungen gelten weiter. Aufwärtsnavigation mit Plattform-Pfeilsymbol.

## Prüfung und Grenzen

**OK:** Native Qt-Builds von 7zqt, 7zqt_fm und Dialogtest; 51 Regressionstests; 16 Kombinationen EN/DE × hell/dunkel × 100/125/150/200 %; Ziel-/Passwortübernahme; Fehleranzeige; echter Worker/GUI-Abbruch; FM-Panel-Persistenz und Kopieren ins andere Panel. Siehe `logs/ui2-*.log`.

**BLOCKED:** Produktionsfreigabe bleibt gemäß `acceptance.json` offen. Diese Änderungen ersetzen keine vollständige Abnahme in einer echten Plasma-Sitzung.

**NOT TESTED:** Pixelidentität mit nativem Windows. Native Qt-Themes, Symbolgrößen und Schriftmetriken unterscheiden sich weiterhin. Die 7zFM-Optionen wurden als Referenz aufgenommen, aber in diesem Schritt nicht umgebaut.

Das vorgeschlagene Installer-Verhalten der AppImage bleibt auf ausdrücklichen Wunsch bis nach den UI-Arbeiten zurückgestellt. AppRun und Installer wurden für diesen UI-Schritt nicht geändert.

## Neue AppImage geprüft

`tests/appimage-smoke.sh IMAGE`: Erststart, idempotenter Zweitstart, verschobener Download, Archivaktion und Deinstallation bestanden. `tests/appimage-gui.sh IMAGE PROBE OUT`: echte Fenster unter X11 und Weston/Wayland; [X11](SCREENSHOTS/ui2/appimage-x11.png), [Wayland](SCREENSHOTS/ui2/appimage-wayland.png). `SEVENZIP_BUILD=WRAPPER python3 -m unittest discover -s tests -p test_backend.py -v`: 13 echte Tests über AppRun bestanden. Der Wrapper leitet `7zqt` und `7zz` an `IMAGE --appimage-extract-and-run --7zqt-exec PROGRAMM` weiter.

Der neue kombinierte Patch besteht `git apply --check` auf dem ursprünglichen Upstream-Pin. Der Build erfolgte mit `packaging/build-appimage.sh --test-build SOURCE BUILD OUT`; die fertige Datei erhielt anschließend den Zusatz `ui2`.
