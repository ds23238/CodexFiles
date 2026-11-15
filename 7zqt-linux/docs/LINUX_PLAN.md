# Linux-Ausbauplan

Stand: 2026-11-15. Dieser Plan hält den vereinbarten Entwicklungsumfang fest.
Er beschreibt geplante Arbeit und bestätigt keine bereits vorhandene oder
auf allen Zielsystemen geprüfte Unterstützung.

## Ziel und Umfang

7-Zip Qt soll eine breit nutzbare Linux-Archivverwaltung werden: für x86_64
und ARM64, unter X11 und Wayland und unabhängig von einer bestimmten
Desktopumgebung. Der vorhandene 7-Zip-Kern, die Qt-Archivdialoge und der
Zweifenster-Dateimanager bleiben die gemeinsame Anwendungsbasis.

Breite Kontextmenü-Unterstützung für die Hauptdateimanager der fokussierten
Desktops gehört zum Entwicklungsumfang. Die Anwendung muss auch ohne
Dateimanager-Erweiterungen vollständig nutzbar sein. Mehrere unterstützte
Dateimanager dürfen auf einem Rechner gleichzeitig integriert sein.

ChromeOS-spezifische Anpassungen, ein ChromeOS-Paket, Android/APK, PWA und
Ports für Windows oder andere Betriebssysteme sind nicht Teil dieses Plans.
Eine mögliche Nutzbarkeit gewöhnlicher Linux-Pakete unter ChromeOS ist kein
gesondertes Entwicklungs- oder Testziel.

## Ausgangsstand

- Festgelegter Qt-Upstream und Projektpatch mit 7-Zip-Kern 26.06.
- Programme: `7zz`, `7zqt` und `7zqt_fm`.
- Bestehende Integrationen für Dolphin, Nautilus und Nemo.
- Vorhandene AppImage-Paketierung und x86_64-Builds.
- Vorhandene automatisierte Tests sowie dokumentierte GUI-/Desktopprüfungen
  mit begrenztem Umfang. Diese Belege sind keine allgemeine Zielsystemabnahme.

Der Ausbau erhält bestehende Funktionen, Sprachdateien, Lizenz- und
Herkunftsnachweise sowie den Schutz fremder Dateien bei Installation und Migration.

## 1. Code, Build und Installation bereinigen

- Plattformnahe Funktionen für externe Dateiöffnung, Prozessstart,
  Verknüpfungen und Laufzeitumgebung an klaren gemeinsamen Stellen bündeln.
- Die bereinigte Host-Umgebung beim Start externer Anwendungen erhalten.
- Fest eingebaute x86_64- und Bibliothekspfade durch ermittelte Zielpfade ersetzen.
- CMake-Mindestversion an tatsächlich verwendete Funktionen anpassen;
  `LINK_LIBRARY:WHOLE_ARCHIVE` verlangt mindestens CMake 3.24.
- Reguläre Installationsregeln für Programme, Übersetzungen, Icons und
  Desktop-Dateien ergänzen; Installationspräfix und Paket-Staging unterstützen.
- Anwendungsbuild, optionale Tests und Paketierung getrennt ausführbar machen.
  Ein normaler Build soll keinen externen Dialog-Testtreiber voraussetzen.
- Qt-Abhängigkeiten und Versionsvoraussetzungen eindeutig dokumentieren und
  unnötige doppelte Erkennung im Build vereinfachen.
- Den festgelegten Upstream-/Patch-Aufbau konsistent und nachvollziehbar halten.

Die Bereinigung erfolgt anhand konkreter Wartungs- und Portierungsprobleme;
eine vollständige Neuschreibung ist nicht vorgesehen.

Ergebnis: gemeinsamer Build- und Installationsweg als Grundlage aller Formate.

## 2. Dateimanager-Abdeckung erweitern

### Zielmatrix

| Desktop / Umgebung | Dateimanager | Geplante Arbeit |
| --- | --- | --- |
| KDE Plasma | Dolphin | Bestehende Integration pflegen und ausbauen; primärer praktischer Testraum des Assistenten |
| GNOME | Nautilus | Bestehende Integration pflegen, API-/Abhängigkeitsgrenzen dokumentieren |
| Cinnamon | Nemo | Bestehende Integration pflegen |
| Xfce | Thunar | Integration ergänzen |
| MATE | Caja | Integration ergänzen |
| LXQt | PCManFM-Qt | Integration ergänzen; eigener Adapter trotz Ähnlichkeit zu PCManFM |
| LXDE | PCManFM | Integration ergänzen; getrennt von PCManFM-Qt behandeln |
| COSMIC | COSMIC Files | Aktuelle öffentliche Integrationsschnittstellen untersuchen und verfügbare Archivaktionen umsetzen |
| Budgie | Nemo beziehungsweise distributionsabhängige Auswahl | Vorhandene Adapter nutzen; tatsächlichen Dateimanager berücksichtigen |
| Hyprland und andere eigenständige Compositoren | Kein festgelegter Dateimanager | Jeweils installierte unterstützte Dateimanager integrieren |

COSMIC ist ein ausdrückliches Ziel. Welche Aktionen technisch möglich sind,
wird zuerst anhand der verfügbaren Schnittstellen geklärt. Fehlende
Erweiterungsschnittstellen werden als Grenze dokumentiert; daraus wird keine
unbelegte Zusage vollständiger Kontextmenüs abgeleitet.

Double Commander und Krusader sind zusätzliche spätere Kandidaten. Sie sind
nicht Voraussetzung für die Abdeckung der oben genannten Hauptdateimanager.

### Gemeinsames Aktionsmodell

Wo die jeweilige Schnittstelle es ermöglicht, sollen vergleichbare Aktionen
für Einzel- und Mehrfachauswahl angeboten werden:

- Dateien und Ordner komprimieren, mit Zugriff auf Verpackoptionen.
- Archive mit Zielauswahl und direkt entpacken, einschließlich Entpacken in
  einen eigenen Ordner, soweit sinnvoll unterstützt.
- Archive prüfen.
- Archive im 7-Zip-Dateimanager öffnen.
- CRC-/SHA-Prüfsummen berechnen.

Die eigentliche Aktionslogik bleibt zentral. Dateimanager-spezifische Adapter
übernehmen Auswahl, Sichtbarkeit, Menüeinträge und sicheren Programmaufruf.
Schnittstellen und Abhängigkeiten werden pro Adapter dokumentiert.

### Installation und Verhalten

- Installierte Dateimanager berücksichtigen; nicht allein aus dem Desktopnamen
  ableiten, welcher Adapter benötigt wird.
- Mehrere Adapter parallel unterstützen und ihren Installationsstatus anzeigen.
- Benötigte Systemmodule verständlich benennen; diese nicht ungefragt über
  Systempaketmanager nachinstallieren.
- Erforderlichen Neustart eines Dateimanagers erklären; laufende Sitzungen
  nicht ungefragt beenden.
- Eigene Dateien bei Aktualisierung und Deinstallation erkennen und fremde
  Konfigurationen erhalten; vorhandenen Migrationsschutz beibehalten.
- Dateipfade als Argumente transportieren, ohne Shell-Auswertung von Namen.
- Mehrfachauswahl, Leerzeichen, Umlaute, Apostrophe, Prozentzeichen und
  führende Bindestriche berücksichtigen.
- Lokale Dateien und nicht unterstützte entfernte URI-Auswahlen unterscheiden;
  Einschränkungen verständlich melden.

Ergebnis: gemeinsame Archivfunktionen mit gezielten Adaptern und einer
nachvollziehbaren Übersicht implementierter und tatsächlich geprüfter Aktionen.

## 3. Linux ARM64 ergänzen

- Anwendung und benötigte Laufzeitkomponenten für ARM64 bauen.
- Paketierungswerkzeuge und Bibliotheken für die jeweilige Zielarchitektur
  auswählen; keine x86_64-Bestandteile unbemerkt übernehmen.
- Für x86_64 und ARM64 möglichst denselben Quell- und Buildweg verwenden.
- Erfolgreiche Übersetzung, automatisierte Funktionstests und tatsächliche
  ARM64-Laufzeitprüfung getrennt dokumentieren.

Die praktische ARM64-Prüfung übernimmt der Nutzer auf geeigneten Zielgeräten.
Fehlende Hardwareprüfung blockiert nicht die übrige Entwicklung; sie bleibt
als ausstehend vermerkt.

## 4. Breite Linux-Kompatibilität gezielt vorbereiten

Die Entwicklungsbasis soll mehrere Distributionen und Desktops ermöglichen,
ohne eine vollständige kombinatorische Testmatrix vom Assistenten zu verlangen.

Orientierung für die spätere Zielsystemprüfung:

| Bereich | Zielauswahl |
| --- | --- |
| Architekturen | x86_64 und ARM64 |
| Distributionen | Debian, Ubuntu LTS, Fedora, eine aktuelle Rolling-Distribution |
| Weitere Distributionskandidaten | openSUSE und weitere Systeme nach Nutzerbedarf |
| Desktops | Plasma, GNOME, Cinnamon, Xfce, MATE, LXQt, LXDE, COSMIC; Budgie über seinen Dateimanager |
| Eigenständige Compositoren | Hyprland und weitere nach Nutzerbedarf |
| Anzeige | X11 und Wayland, soweit die jeweilige Umgebung sie unterstützt |

Konkrete Versionen werden mit den tatsächlichen Prüfungen festgehalten.
Qt-Mindestversion, Laufzeitbibliotheken und bei AppImages die verwendete
glibc-Basis werden dokumentiert. Eine musl-/Alpine-Portierung ist ein
gesonderter späterer Kandidat und nicht durch einen glibc-Build abgedeckt.

Anwendungslauffähigkeit, Darstellung, Dateimanager-Integration und vollständige
Desktopprüfung sind getrennte Aussagen. Eine implementierte Integration wird
nicht automatisch als auf dem Zielsystem bestätigt geführt.

## 5. Zuständigkeiten und Prüfverfahren

### Assistent

- Implementierung, Buildbereinigung, Adapter und Paketierung umsetzen.
- Geeignete automatisierte Funktions-, Argumenttransport- und
  Installationstests ausführen.
- Praktische GUI- und Kontextmenüprüfungen auf Plasma mit Dolphin konzentrieren,
  soweit die verfügbare Umgebung sie tatsächlich ermöglicht.
- Für andere Integrationen Schnittstellen prüfen und gezielte automatisierte
  Prüfungen vorbereiten; daraus keine echte Desktop-Abnahme ableiten.
- Eine kompakte manuelle Prüfliste und Ergebnismatrix für den Nutzer bereitstellen.

### Nutzer

- Die genaue Prüfung der weiteren Distributionen, Desktops und Dateimanager
  auf den tatsächlichen Zielsystemen übernehmen.
- ARM64 auf geeigneter Hardware prüfen.
- Versionsangaben, Ergebnisse und reproduzierbare Fehler zurückmelden.

Die Ergebnismatrix unterscheidet mindestens: geplant, implementiert,
automatisiert geprüft, praktisch bestätigt und bekannte Einschränkungen.
Eine ausstehende breite Zielsystemprüfung ist kein pauschaler Entwicklungsstopp.

### Vorgesehene manuelle Prüfliste

- Start, Sprache, Icons, Skalierung und grundlegende Bedienung.
- Komprimieren, Entpacken, Prüfen und CRC-/SHA-Berechnung.
- Verschlüsselte Archive, Mehrteiler und Archivbearbeitung.
- Einzel-/Mehrfachauswahl sowie problematische Dateinamen im Kontextmenü.
- Externe Dateiöffnung, Editoraufruf und Drag-and-drop, soweit unterstützt.
- Installation, Aktualisierung, Deinstallation und Erhalt fremder Dateien.

## 6. Paketformate vorbereiten

| Format | Zweck | Voraussetzungen |
| --- | --- | --- |
| `.tar.xz` | Entpackbares Programmpaket | Verzeichnisstruktur, Startweg und benötigte Host-Bibliotheken dokumentieren |
| AppImage | Einfacher Download mit gebündelter Laufzeit | Zielarchitektur und Laufzeitbasis berücksichtigen; bestehende Host-Umgebungsbereinigung erhalten |
| `.deb` | Installation über Debian-Paketverwaltung | Unterstützte Debian-Basis, korrekte Abhängigkeiten, Starter, Icons und saubere Deinstallation |

Diese Formate sind für x86_64 und ARM64 vorgesehen. Das entpackbare Archiv
ist kein natives Distributionspaket und nicht automatisch auf jedem Linux
lauffähig. ZIP ist für Linux-Dateirechte und Links nicht das bevorzugte Format.

Native Pakete nutzen soweit sinnvoll Systembibliotheken. Die Interaktion
zwischen Paketinstallation und bestehenden benutzerspezifischen Integrationen
wird berücksichtigt, damit keine doppelten oder verwaisten Einträge entstehen.
Ubuntu-Kompatibilität eines Debian-Pakets wird nicht ungeprüft vorausgesetzt.

RPM und eine eigene APT-Paketquelle sind spätere Erweiterungen.

## 7. Reihenfolge und Arbeitspakete

1. Gemeinsame Build-/Installationsbasis und konkrete Codeprobleme bereinigen.
2. Gemeinsame Integrationslogik festigen; vorhandene Adapter erhalten.
3. Zusätzliche Adapter für Thunar, Caja, PCManFM-Qt und PCManFM umsetzen;
   COSMIC-Schnittstellen früh untersuchen und mögliche Integration ergänzen.
4. ARM64-Build und architekturunabhängige Paketierung ergänzen.
5. Archiv-, AppImage- und Debian-Pakete aus der gemeinsamen Basis erzeugen.
6. Nutzerprüfungen aufnehmen und daraus Korrekturen sowie Kompatibilitätsangaben
   ableiten.

Die Arbeitspakete dürfen sich sinnvoll überlappen. Vor jedem Adapter wird die
aktuelle Schnittstelle geprüft; die praktische lokale Referenz bleibt
Plasma/Dolphin. Es wird keine vollständige Testinstallation aller Desktops
beim Assistenten vorausgesetzt.

## Veröffentlichungsplanung

Ein finaler Release ist aktuell nicht beauftragt. Die folgenden Punkte werden
für eine spätere Veröffentlichung vorgemerkt und sind keine zusätzlichen
Freigabe- oder Kennzeichnungsvoraussetzungen für die jetzige Entwicklung:

- Versionierte Buildumgebungen und automatisierte Paket-Erzeugung ausbauen.
- Paketnamen und Architektur-/Abhängigkeitsangaben konsistent halten.
- Vor einer finalen Veröffentlichung den vorgesehenen Unterstützungsumfang
  und angemessene Freigabekriterien mit den Nutzerprüfungen festlegen.
- Dann Prüfsummen, Lizenzhinweise, Änderungsübersicht, Installationsanleitungen
  und belegte Kompatibilitätsangaben zusammenstellen.
- Späteren Updateweg bestimmen: zunächst Downloads; gegebenenfalls danach
  APT-Paketquelle und weitere native Paketformate.

Für die aktuellen Builds wird keine zusätzliche besondere Testbuild-Kennzeichnung
oder Umbenennung eingeführt. Bestehende Namen und historische Testbelege bleiben
erhalten. Bestehende technische Veröffentlichungssperren werden durch dieses
Planungsdokument weder geändert noch als zusätzliche Voraussetzung für die
beschriebenen Entwicklungsarbeiten ausgeweitet.

## Umsetzungsstand

Der erste Ausbau ist implementiert: Build-/Installationsbasis, zusätzliche
Dateimanager-Adapter, ARM64-Cross-Build, Archiv-/DEB-Pakete für beide Architekturen
und eine aktuelle x86_64-AppImage. [Prüfungen und offene Grenzen](LINUX_EXPANSION_REPORT.md)
sind getrennt dokumentiert. Eine ARM64-AppImage und die tatsächliche breite
Zielsystemprüfung stehen aus; die [Prüfliste](TARGET_SYSTEM_CHECKLIST.md) ist vorbereitet.
