# Desktop-Unterstützung

Recherche-/Teststand: 2026-11-15. Die App benötigt Qt, keine laufende Plasma-Sitzung. Die Dateimanager-Erweiterungen sind voneinander unabhängig und können auf demselben Rechner installiert sein.

| Umgebung | Aktueller Zielstand | Implementierung | Tatsächlich geprüft |
|---|---|---|---|
| Plasma | Plasma 6 | X11/Wayland, Dolphin-Service-Menüs, expliziter Flat-Menu-Schalter | Bisherige native/Service-Menü-Tests; vollständige aktuelle Sitzung offen |
| GNOME | GNOME 51.x | Wayland, Desktop-Kennung, Nautilus-MenuProvider für API 4.1/4.0 | Echte GObject-/Nautilus-Objekte mit Nautilus 48.3 / API 4.0; Menüaktivierung erzeugt echtes ZIP; vollständige GNOME-51-Sitzung offen |
| Hyprland | 0.57.2 | Native Wayland-Client-Plugins, gemeinsame Desktop-Kennung und X11-Fallback; Kontextmenüs abhängig vom gewählten Dateimanager | Tatsächliche Wayland-Fenster unter Weston; vollständige Hyprland-0.57.2-Sitzung offen |
| Cinnamon | 6.8.0, Nemo 6.8.3 | X11/Wayland, Nemo-Aktionen mit lokaler Dateiauswahl und direktem Argumenttransport | Echtes Nemo 6.4.5 unter Xvfb: sichtbares Menü und ZIP-Erzeugung mit Apostroph/Prozent im Dateinamen; aktuelle vollständige Sitzung offen |

Die aktuellen Zielstände sind **keine Behauptung**, dass diese vollständigen Desktops bereits in genau diesen Versionen abgenommen wurden. Die Testumgebung ist Debian 13 / Qt 6.8.2. Neuere Desktop-Versionen wurden anhand der aktuellen offiziellen Schnittstellen berücksichtigt; freigegeben werden sie erst nach realen Sitzungsprüfungen.

## Pfade und Migration

- Projekt: `7zqt-linux/`.
- AppImage: `${XDG_DATA_HOME:-~/.local/share}/7zqt/7zqt.AppImage`.
- Anwendungsstarter: `applications/org.7zqt.linux.desktop`; Wayland-App-ID `org.7zqt.linux`; X11-WM_CLASS `7zqt_fm`.
- Dolphin: `kio/servicemenus/7zqt-{compress,archives}.desktop`.
- Nautilus: `nautilus-python/extensions/sevenzip_qt.py` und private Aktionskonfiguration `7zqt/desktop.json`.
- Nemo: `nemo/actions/7zqt-*.nemo_action`.

Der Installer prüft alte und neue Ziele vor dem Überschreiben. Die bisherige Installation unter `7zqt-plasma6` wird anhand ihrer ursprünglichen Kennzeichnung und des SHA256-Belegs erkannt. Alte Menüeinträge werden auf den neuen Speicherort umgestellt; fremde Dateien und veränderte Imagekopien blockieren die Migration. Sperren beider Generationen verhindern einen parallelen eigenen Installationslauf.

Ein gerade als Quelle verwendetes altes Image wird erst durch die ausdrücklich gewählte Download-Entfernung gelöscht. Eine ausdrücklich behaltene Quelle bleibt auch bei späteren Starts erhalten. Alte Repository-Downloads liegen weiter unter `7zqt-plasma6/test-builds/`; ihre bisherigen Links bleiben gültig.

## Grenzen und Voraussetzungen

Nautilus benötigt sein Systemmodul `nautilus-python` / `python3-nautilus`. Das Modul wird nicht aus der AppImage in den Nautilus-Prozess injiziert; dadurch bleibt die Python-/GObject-ABI des Dateimanagers korrekt. Unter GNOME weist der Installationsdialog auf diese Voraussetzung und den erforderlichen Nautilus-Neustart hin. Die Anwendung selbst lässt sich ohne dieses optionale Kontextmenü-Modul starten.

Hyprland bringt keinen festen Dateimanager mit. Die vorbereiteten Erweiterungen funktionieren dort mit Dolphin, Nautilus oder Nemo; weitere Dateimanager sind nicht stillschweigend mit eingeschlossen. Es werden keine Hyprland-Konfigurationen oder fremden Menüdateien überschrieben.

Bei X11-/Wayland-Tests werden echte Fenster gerendert. Umgebungsnamen wie `XDG_CURRENT_DESKTOP=GNOME` prüfen nur die Wahl des Installationshinweises und die Laufzeitkonfiguration; sie simulieren keinen GNOME-Compositor.

## Quellen

- [GNOME 51 Release Notes](https://release.gnome.org/51/).
- [nautilus-python 4.2.0 und Änderungen für Nautilus 49+](https://github.com/GNOME/nautilus-python/blob/master/NEWS.md).
- [Aktuelle Nautilus-MenuProvider-Schnittstelle](https://gnome.pages.gitlab.gnome.org/nautilus-python/class-nautilus-python-menu-provider.html).
- [Erweiterungspfade und Neustart](https://gnome.pages.gitlab.gnome.org/nautilus-python/nautilus-python-overview.html).
- [Hyprland 0.57.2](https://github.com/hyprwm/Hyprland/releases/tag/v0.57.2) und [ergänzende Desktop-Dienste](https://wiki.hypr.land/useful-utilities/must-have/).
- [Cinnamon 6.8.0](https://github.com/linuxmint/cinnamon/releases/tag/6.8.0), Tag-Commit `9ab3e561caae487f5b5053b525d4a6779ddd80be`.
- [Nemo 6.8.3](https://github.com/linuxmint/nemo/releases/tag/6.8.3), Tag-Commit `f2dc10777dcb0d025b24db455f0a6ee1ae81619c`.
- [Offizielles Nemo-Aktionsformat](https://github.com/linuxmint/nemo/blob/master/files/usr/share/nemo/actions/sample.nemo_action).

Die UI5-Korrektur für gemeinsame Anwendungs-/Fenstericons und deren tatsächliche Prüfungen stehen in [WINDOW_ICONS.md](WINDOW_ICONS.md).

## Erweiterung des Linux-Plans

Seit dem Linux-Ausbau sind zusätzlich Adapter für Thunar (Xfce), Caja (MATE),
PCManFM-Qt (LXQt), PCManFM (LXDE) und aktuelle COSMIC Files implementiert.
Budgie nutzt den jeweiligen Dateimanager; Hyprland hat keinen festgelegten.
Das sind Implementierungsstände, keine bestätigten vollständigen Sitzungen.

Der Assistent prüft praktisch Plasma/Dolphin als Referenz; in dieser Umgebung
wurden tatsächliche Dolphin-Menüs unter Xvfb geprüft, keine vollständige
Plasma-Sitzung. Weitere Zielsysteme einschließlich ARM64-Hardware prüft der Nutzer.
[Ausbaubericht](LINUX_EXPANSION_REPORT.md), [Prüfliste](TARGET_SYSTEM_CHECKLIST.md)
und [Adaptervoraussetzungen](PACKAGING.md) halten diese Grenzen getrennt fest.
Die älteren Tabellen und Abnahmebelege oben behalten ihren historischen Umfang.
