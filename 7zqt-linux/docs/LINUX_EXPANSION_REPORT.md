# Linux-Ausbau: Umsetzung und Prüfstand

Stand: 2026-11-15. Umsetzung des [Linux-Plans](LINUX_PLAN.md), keine finale
Veröffentlichung. Die bestehenden historischen AppImages und Abnahmebelege
bleiben unverändert. Dieser Bericht unterscheidet implementierte Adapter,
automatisierte Prüfungen und tatsächliche Desktopnutzung.

## Umgesetzt

- Zusätzlicher kleiner Build-/Installationspatch auf den unveränderten
  Engine-26.06-Patch; beide Dateien werden gegen Prüfsummen geprüft.
- Bootstrap erkennt die vollständige Patchserie über einen temporären Git-Index;
  der echte Index und lokale Quelländerungen werden nicht zurückgesetzt.
- CMake ab 3.24, Qt ab 6.4, reguläre Installation und standardmäßig kein externer
  Testtreiber. Fehlendes Qt bei aktiviertem GUI-Build ist ein Konfigurationsfehler.
- Installierte Sprachdateien unter `share/7zqt/Lang`, weiterhin kompatibel mit
  dem `Lang`-Verzeichnis neben Build-/AppImage-Programmen.
- Debian-Multiarch-Toolchain für ARM64 mit Host-Qt-Werkzeugen.
- Native Archiv-/DEB-Paketierung; ELF-Architektur und Debian-Bibliotheksabhängigkeiten
  werden aus den tatsächlichen Programmen ermittelt. DEB-CLI heißt `7zqt-cli`,
  um das offizielle `7zz` nicht zu überschreiben.
- Explizite benutzerspezifische Einrichtung über `7zqt-integrate`, automatische
  Dateimanager-Erkennung und manuelle Auswahl mehrerer Adapter.
- Caja-Provider, DES-EMA-Aktionen für PCManFM/PCManFM-Qt, Thunar-XML-Aktionen
  und COSMIC-RON-Aktionen. Gemeinsame Einstellungen werden gezielt ergänzt;
  separate Belege erlauben das Entfernen eigener Einträge bei Erhalt persönlicher.
- AppRun ohne feste x86_64-Bibliotheksverzeichnisse; native AppImage-Werkzeuge
  für x86_64 und aarch64 mit fixierten SHA256-Werten vorbereitet.

Der installierte Qt-Code ist weiterhin derselbe Archivkern mit Qt-Callbacks;
es wurde keine zusätzliche Archivimplementierung eingeführt.

## Tatsächlich geprüfte Umgebung

Debian 13, x86_64, GCC 14.2, CMake 3.31.6, Qt 6.8.2; ARM64-Cross-Compiler
GCC 14.2 und passende Debian-ARM64-Bibliotheken. Docker wurde als lokale
Buildumgebung genutzt, GitHub Actions wurde nicht verwendet.

Eine erste zu große Containerumgebung überschritt das Speicherlimit. Der
Build wurde mit einer kleineren Umgebung ausgeführt. Nach Abschluss der
Cross-Builds wurden deren Compiler aus dem laufenden temporären Container
entfernt, um Platz für den Dolphin-Test zu schaffen. Die wiederverwendbare
[Buildumgebung](../packaging/Dockerfile.build) enthält weiterhin die Cross-Werkzeuge.
Die Basisschicht ist fixiert; APT-Pakete sind kein vollständig eingefrorener Snapshot.

| Prüfung | Ergebnis und Beleg |
| --- | --- |
| x86_64: `7zz`, `7zqt`, `7zqt_fm`, Testtreiber | Erfolgreich gebaut; [Buildlog](logs/linux-expansion/native-build.log) |
| ARM64: `7zz`, `7zqt`, `7zqt_fm` | Erfolgreicher Cross-Build; [Buildlog](logs/linux-expansion/arm64-build.log) |
| 80 automatisierte Tests | Alle bestanden, einschließlich tatsächlicher Archiv-Roundtrips und Nautilus-GObject-/Aktivierungsprüfung; [Log](logs/linux-expansion/native-tests.log) |
| Qt-Dateimanager und Dialoge x86_64 | Interner Selbsttest und echte X11-Dialogprüfung unter Xvfb bestanden; gleicher Testlog |
| Dolphin-Kontextmenü | Tatsächliches Dolphin unter Xvfb: Menüaktion erzeugt ZIP, anschließend mit 7zz geprüft; [Log](logs/linux-expansion/dolphin.log) |
| Dolphin mit Sonderzeichen im Integrationspfad | Ebenfalls ZIP über Menü erzeugt; [Log](logs/linux-expansion/dolphin-special-paths.log) |
| ARM64 unter QEMU 10 | CLI startet und Dateimanager besteht internen Offscreen-Selbsttest; [Log](logs/linux-expansion/arm64-emulation.log) |
| ARM64-Archiv-Roundtrip unter QEMU | Qt-Komprimierung, CLI-Prüfung, Qt-Entpacken und Bytevergleich bestanden; [Log](logs/linux-expansion/arm64-roundtrip.log) |
| x86_64-/ARM64-Archiv und DEB | Alle vier Pakete erzeugt; Layout, Dateirechte, Abhängigkeiten und ELF-Architektur zusätzlich geprüft; [Log](logs/linux-expansion/package-layout.log) |
| Entpacktes ARM64-Paket unter QEMU | Start und deutsche Übersetzung aus relocatierbarer Installationsstruktur geprüft; [Log](logs/linux-expansion/arm64-package-language.log) |
| x86_64-DEB installieren | Tatsächlich installiert, deutsche Sprachdateien aus installierter Struktur geladen, Dolphin-Adapter installiert/Status/entfernt; [Log](logs/linux-expansion/deb-install.log) |
| x86_64-AppImage | Neu gebündelt; tatsächliches Image startet und besteht Dateimanager-Selbsttest; [Log](logs/linux-expansion/appimage-selftest.log) |
| ARM64-AppImage | Hier nicht erzeugt: native Bündelumgebung erforderlich; [Diagnose](logs/linux-expansion/arm64-appimage-attempt.log) |
| Frischer Bootstrap und Wiederholung | Beide Patches erfolgreich angewendet, erneuter Aufruf erkennt vollständige Serie; lokale Änderung im Prüfcheckout wird erhalten und führt zum Abbruch |
| CLI ohne Qt | CMake mit `BUILD_QT_GUI=OFF` erfolgreich konfiguriert; CLI wurde außerdem als Teil beider Gesamtbuilds gebaut |

Die kurzen Buildlogs zeigen die abschließende inkrementelle Konfiguration nach
dem initialen Compilerlauf; ELF-Architekturen und tatsächlich ausgeführte Programme
werden zusätzlich durch Paket- und Emulationsprüfungen bestätigt.

## Neue Integrationen: geprüfte Schnittstellen, offene Sitzungsprüfung

| Adapter | Anbindung | Verbleibende Grenze |
| --- | --- | --- |
| Caja | System-Python, Caja 2.0 MenuProvider, eigenes 7-Zip-Untermenü | Implementiert; keine tatsächliche Caja-Sitzung geprüft |
| Thunar | Gemeinsame `uca.xml`, einzelne eigene Aktionen mit Beleg | XML-Erhalt, Wiederholung, Konflikt und Argumenttransport automatisiert geprüft; Archivfilter über Dateinamensmuster; Menütexte zunächst Englisch |
| PCManFM / PCManFM-Qt | Gemeinsames DES-EMA-Verzeichnis `file-manager/actions` | Format und Argumenttransport geprüft; keine Sitzung beider Dateimanager; statische DE-/EN-Texte |
| COSMIC Files | `context_actions`-Liste unter `com.system76.CosmicFiles/v1` | RON-Ergänzung/Erhalt/Konflikte geprüft; keine tatsächliche COSMIC-Sitzung; kein MIME-Filter im geprüften Schema; Menütexte zunächst Englisch |

Für COSMIC werden Archivaktionen deshalb bei Dateiauswahl allgemein angeboten;
der Archivkern prüft die Eingabe. Die Anwendung beendet keine laufenden
Dateimanager und installiert erforderliche Python-Systemmodule nicht selbst.
Fehlende Module und erforderliches Neuladen sind bei der Nutzerprüfung zu beachten.

Geprüfte öffentliche Schnittstellen:

- [COSMIC-Aktionsschema, Commit 2c20e74](https://github.com/pop-os/cosmic-files/blob/2c20e74a0bd01c5d24ffe730290b152a46d983be/src/context_action.rs),
  [Konfigurationsfeld](https://github.com/pop-os/cosmic-files/blob/2c20e74a0bd01c5d24ffe730290b152a46d983be/src/config.rs),
  [Exec-Argumentverarbeitung](https://github.com/pop-os/cosmic-files/blob/2c20e74a0bd01c5d24ffe730290b152a46d983be/src/mime_app.rs).
- [PCManFM-Qt Custom Actions](https://github.com/lxqt/pcmanfm-qt/wiki/custom_actions).
- [Caja-Python-Erweiterungen](https://github.com/mate-desktop/python-caja),
  [MenuProvider-Beispiel](https://github.com/mate-desktop/python-caja/blob/master/examples/open-terminal.py).
- [Thunar-Aktionsimplementierung](https://github.com/xfce-mirror/thunar/blob/master/plugins/thunar-uca/thunar-uca-model.c),
  [Thunar Custom Actions](https://docs.xfce.org/xfce/thunar/custom-actions).

## Was der Nutzer auf Zielsystemen prüft

Weitere Distributionen/Desktops, echte ARM64-Geräte und vollständige aktuelle
Plasma-/Wayland-Sitzungen sind hier nicht abgenommen. Xvfb ist ein tatsächlicher
X11-Fenstertest, aber keine vollständige Plasma-Sitzung. QEMU-Offscreen ist keine
ARM64-Hardwareabnahme. Die [manuelle Prüfliste](TARGET_SYSTEM_CHECKLIST.md)
führt die offenen Kombinationen auf.

Die neuen Binärpakete basieren auf Debian 13 und Qt 6.8.2. Sie werden nicht als
universell lauffähig auf älteren Distributionen oder musl/Alpine bezeichnet.
Die aktuelle x86_64-AppImage wurde hier auf ihrer Buildumgebung geprüft,
nicht auf einer breiten Auswahl frischer Zielsysteme.

Die bisherigen Veröffentlichungsregeln und `acceptance.json` bleiben historisch
unverändert. Eine finale Veröffentlichung und zusätzliche aktuelle Buildkennzeichnung
wurden nicht eingeführt. Bedienung, Adapterauswahl und Paketvoraussetzungen:
[Paketanleitung](PACKAGING.md).
