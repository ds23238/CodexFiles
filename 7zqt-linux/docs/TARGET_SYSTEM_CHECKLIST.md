# Manuelle Zielsystemprüfung durch den Nutzer

Implementierung und tatsächliche Bestätigung getrennt festhalten. Der Assistent
prüft automatisiert und praktisch Dolphin; die breite Prüfung auf realen
Distributionen, Desktops und ARM64-Geräten übernimmt der Nutzer. Nicht jede
Distribution muss mit jedem Desktop kombiniert werden.

## Pro Prüfsystem festhalten

- Distribution und Version, CPU-Architektur, verwendetes Paket samt SHA256.
- Desktop/Compositor und Version, X11 oder Wayland.
- Dateimanager und Version, Qt-Version, optionales Erweiterungsmodul.
- Status pro Fall: bestanden / fehlgeschlagen / nicht geprüft / nicht anwendbar.
- Bei Fehlern: genaue Auswahl, Aktion, Ergebnis, Meldung und Schritte zum Nachstellen.

## Prüffälle

| Fall | Erwartung |
| --- | --- |
| Installation und Start | Richtige Architektur, Programme und Icons vorhanden |
| Deutsch/Englisch und Skalierung | Sprache nachvollziehbar, alle Bedienelemente erreichbar |
| Komprimieren | 7z und ZIP; einzelne Datei, Ordner, Mehrfach- und gemischte Auswahl |
| Entpacken | Zielauswahl, direkt, eigener Ordner; Abbruch und Überschreiben |
| Integrität | Archivtest und CRC-/SHA-Prüfsummen |
| Verschlüsselung | Erstellen, Öffnen, falsches Passwort, Abbruch |
| Mehrteiler | Erstellen und Entpacken mit vollständigen und fehlenden Teilen |
| Archivbearbeitung | Hinzufügen, Entfernen, Umbenennen und Bearbeiten mit Rückschreiben |
| Dateinamen | Umlaute, Leerzeichen, Apostroph, Prozent, führender Bindestrich |
| Dateimanager-Aktionen | Sichtbarkeit, richtige Auswahl, keine verlorenen Argumente |
| Mehrere Dateimanager | Parallele Adapter ohne doppelte/falsche Aktionen |
| Externe Anwendungen | Öffnen/Editor ohne Übernahme gebündelter Qt-/Python-Pfade |
| Drag-and-drop | Hinein und heraus, soweit vom Dateimanager unterstützt |
| Installation erneut ausführen | Aktualisiert eigene Einträge ohne Duplikate |
| Persönliche Aktionen | Thunar/COSMIC-Einträge und fremde Dateien bleiben erhalten |
| Deinstallation | Nur eigene Aktionen entfernen; App-Paket danach entfernen |

## Zielübersicht zum Ausfüllen

| Desktop | Dateimanager | Implementiert | Praktische Nutzerbestätigung |
| --- | --- | --- | --- |
| Plasma | Dolphin | Ja | Offen; vorhandener Xvfb-Menütest siehe Bericht |
| GNOME | Nautilus | Ja | Offen; vorhandene API-Prüfung siehe Bericht |
| Cinnamon | Nemo | Ja | Offen für den neuen Quellstand |
| Xfce | Thunar | Ja | Offen |
| MATE | Caja | Ja | Offen |
| LXQt | PCManFM-Qt | Ja | Offen |
| LXDE | PCManFM | Ja | Offen |
| COSMIC | COSMIC Files mit context_actions | Ja | Offen |
| Budgie | Installierter unterstützter Dateimanager | Über dessen Adapter | Offen |
| Hyprland | Gewählter unterstützter Dateimanager | Über dessen Adapter | Offen |

Debian, Ubuntu LTS, Fedora und eine Rolling-Distribution bilden die erste
Distributionsauswahl; openSUSE und weitere Systeme können ergänzt werden.
ARM64-Emulation ist keine Bestätigung auf echter ARM64-Hardware.
