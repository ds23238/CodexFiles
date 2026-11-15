# Quellzwischenstand 2026-11-15 — kein AppImage-Release

7-Zip-Engine 26.06 dreiseitig in MSteam/7zip-qt integriert. Zweispaltiger
Qt-Komprimierungsdialog mit Scrollbereich, Fokusreihenfolge, Verschlüsselung
und weiter funktionierendem Optionsdialog. Fehler bei ZIP-Vorauswahl behoben.
Dolphin-Bridge und Installer gegen unbeabsichtigtes Überschreiben fremder
Dateien, Symlinks, problematische Dateinamen und Wildcard-Auswertung gehärtet.
Desktop-Aktionskennungen korrigiert; Standard-Untermenü und expliziter
flacher Modus. AppRun bereinigt fremde Qt-Plugin-Pfade. Paketierungsentwurf
enthält einen eigenen Python-Interpreter und eine vorgeschaltete Belegprüfung.

Nachweise: unveränderter Baseline-Build, unabhängiger Neuaufbau aus Pin/Patch,
50 automatisierte Tests, Dateimanager-Selbsttest, 16 echte Qt-Dialogvarianten,
nativer GUI-Roundtrip, echter Dolphin-Klickpfad bis zum validierten ZIP und
Wayland-Dialoglauf unter Weston. Vollständige Einzelstatus siehe BUILD_REPORT.

Keine AppImage-Datei erstellt oder veröffentlicht: vollständige Plasma-Sitzung,
interaktive Randfälle, sämtliche Menüs und tatsächlicher AppImage-Lebenszyklus
sind noch nicht vollständig abgenommen. Kein production-ready-Status,
keine Signatur und keine AppImage-SHA256. Der Entwurf der Paketierung ist
nicht durch einen erfolgreich gebündelten und auf frischer Zieldistro
getesteten Lauf belegt.

Zusätzliche CI-Abnahme: Ubuntu24.04/Qt6.4 baut und besteht native Tests,
Dialogmatrix und Weston-Wayland-Test auf Quellcommit 216058c. Der gesamte
Workflow bleibt wegen ausgeschöpfter GitHub-Artefaktquote fehlgeschlagen;
Details und belegte Schrittstatus stehen im BUILD_REPORT.

## Nachtrag: experimenteller Testbuild

Nach ausdrücklicher Freigabe des Auftraggebers ist ein ca. 46-MiB-Test-AppImage
unter `test-builds/` direkt im Git abgelegt. Kein Produktionsrelease. 51 Tests,
reale Image-Lifecycle-Prüfung und X11-/Wayland-GUI-Nachweise liegen bei.
Die Testanleitung enthält Download, SHA256, Start und Deinstallation.
