# Prüfung der deutschen Oberfläche

Der vorherige Testumfang hatte mehrere Dialoge nicht erfasst. Dabei blieben unter anderem Texte im Linkdialog, die Prüfsummenergebnisse, die Algorithmusauswahl, Teile der Komprimierungsoptionen und Auswahl-/Favoritenmenüs englisch.

UI4 erfasst **36 tatsächliche Ansichten pro Sprache**, einschließlich des Dateimanager-Hauptfensters und seiner Menüs. Die Bilder werden direkt aus der neuen AppImage aufgenommen; für diesen Lauf wird `7ZIP_LANG_DIR` entfernt, damit ausschließlich die **mitgelieferten Sprachdateien** und `qtbase_de.qm` verwendet werden. Die Quelldateien erzeugen echte Qt-Dialoge, keine nachgebauten Ersatzoberflächen.

## Korrekturen

- Prüfsummennamen und Ergebnisbeschriftungen verwenden die vorhandenen 7-Zip-Ressourcen-IDs. Hashwerte und Berechnungen bleiben unverändert.
- Qt-/Linux-spezifische Texte erhalten deutsche Ergänzungen. Noch nicht zugeordnete statische Texte können über die mitgelieferte englische Original-Ressourcentabelle auf die deutsche Übersetzung aufgelöst werden.
- „Alle (*)“, Linkart und Linkziel, „Datei:“, „Aufzuteilende Datei:“, die Benchmark-Schaltfläche sowie Favoriten-/Auswahltexte sind übersetzt.
- Der zusätzliche Benchmark-Modus erhält eine deutsche Beschriftung „Benchmark (Gesamt)“ über die bestehende Befehls-ID 902.
- Mnemonics sind mit ihren Eingabefeldern verbunden; dadurch werden `&`-Zeichen in den Feldbeschriftungen nicht mehr wörtlich dargestellt und die Tastaturkürzel funktionieren.
- Qt-eigene Dateiauswahl, Schaltflächen und Kontextbefehle verwenden den deutschen Qt-Katalog.

## Prüfumfang und Grenzen

`tests/appimage-dialog-audit.sh` öffnet die tatsächlichen Dialogklassen bzw. die echten Rückfragepfade. Jeder Optionsreiter wird separat geöffnet. Neben Bildern werden sichtbare Beschriftungen, Tooltips, Menüaktionen, Tabellenüberschriften und alle Auswahlwerte protokolliert. Der Benchmark wird mit begrenztem Wörterbuch und einem Thread initialisiert.

`tests/check-dialog-translations.py` kontrolliert die vollständige Ansichtenliste, prüft verbliebene englische Bedientexte und fordert wichtige deutsche Beschriftungen ausdrücklich ein. Sprachbezeichnungen in ihrer jeweiligen Muttersprache, Dateinamen, Hardwaredaten und technische Kennungen wie AES, CRC, MB oder „Benchmark“ werden getrennt behandelt; das sind keine fehlenden Übersetzungen.

Die Dialogprüfung verwendet kontrollierte Beispieldaten. Insbesondere die Prüfsummenansicht zeigt Daten eines Dialog-Fixtures; echte Archiv-/Hashoperationen werden separat über die neue AppImage geprüft. Die Prüfung ersetzt keine vollständige Sitzung auf jeder Ziel-Distribution und keine Abnahme sämtlicher möglicher Betriebssystem-Fehlermeldungen. Die deutsch/englisch geprüfte Bedienoberfläche wird nicht als vollständige Prüfung aller mitgelieferten Fremdsprachen ausgegeben.

```bash
bash tests/appimage-dialog-audit.sh IMAGE OUT
bash tests/dialog-audit.sh BUILD SOURCE OUT
bash tests/dialog-matrix.sh BUILD SOURCE OUT
bash tests/language-startup.sh BUILD SOURCE
```

Die neue Testdatei und ihre Prüfsumme stehen unter [test-builds](../test-builds/README.md). Weitere echte Prüfungen: Installer-Abbruch/Behalten/Entfernen, Installationsfehler und fehlende Löschberechtigung; Migration der vorherigen UI3-AppImage; X11 und Wayland; Nautilus-GObject-Menüaktivierung; tatsächliche Nemo-Menüaktion.

## Bildergalerie

Die folgenden Einzelbilder sind unveränderte Fensteraufnahmen. Die Manifestdateien enthalten die erfassten Texte: [Deutsch](SCREENSHOTS/ui4/de/manifest.json), [Englisch](SCREENSHOTS/ui4/en/manifest.json).

| Ansicht | Deutsch | Englisch |
|---|---|---|
| compress-7z | [Bild](SCREENSHOTS/ui4/de/compress-7z.png) | [Bild](SCREENSHOTS/ui4/en/compress-7z.png) |
| compress-zip | [Bild](SCREENSHOTS/ui4/de/compress-zip.png) | [Bild](SCREENSHOTS/ui4/en/compress-zip.png) |
| compress-tar | [Bild](SCREENSHOTS/ui4/de/compress-tar.png) | [Bild](SCREENSHOTS/ui4/en/compress-tar.png) |
| compression-options | [Bild](SCREENSHOTS/ui4/de/compression-options.png) | [Bild](SCREENSHOTS/ui4/en/compression-options.png) |
| extract | [Bild](SCREENSHOTS/ui4/de/extract.png) | [Bild](SCREENSHOTS/ui4/en/extract.png) |
| progress | [Bild](SCREENSHOTS/ui4/de/progress.png) | [Bild](SCREENSHOTS/ui4/en/progress.png) |
| hash-methods | [Bild](SCREENSHOTS/ui4/de/hash-methods.png) | [Bild](SCREENSHOTS/ui4/en/hash-methods.png) |
| hash-results | [Bild](SCREENSHOTS/ui4/de/hash-results.png) | [Bild](SCREENSHOTS/ui4/en/hash-results.png) |
| password | [Bild](SCREENSHOTS/ui4/de/password.png) | [Bild](SCREENSHOTS/ui4/en/password.png) |
| overwrite | [Bild](SCREENSHOTS/ui4/de/overwrite.png) | [Bild](SCREENSHOTS/ui4/en/overwrite.png) |
| memory | [Bild](SCREENSHOTS/ui4/de/memory.png) | [Bild](SCREENSHOTS/ui4/en/memory.png) |
| split | [Bild](SCREENSHOTS/ui4/de/split.png) | [Bild](SCREENSHOTS/ui4/en/split.png) |
| link | [Bild](SCREENSHOTS/ui4/de/link.png) | [Bild](SCREENSHOTS/ui4/en/link.png) |
| benchmark | [Bild](SCREENSHOTS/ui4/de/benchmark.png) | [Bild](SCREENSHOTS/ui4/en/benchmark.png) |
| fm-options-0 | [Bild](SCREENSHOTS/ui4/de/fm-options-0.png) | [Bild](SCREENSHOTS/ui4/en/fm-options-0.png) |
| fm-options-1 | [Bild](SCREENSHOTS/ui4/de/fm-options-1.png) | [Bild](SCREENSHOTS/ui4/en/fm-options-1.png) |
| fm-options-2 | [Bild](SCREENSHOTS/ui4/de/fm-options-2.png) | [Bild](SCREENSHOTS/ui4/en/fm-options-2.png) |
| fm-options-3 | [Bild](SCREENSHOTS/ui4/de/fm-options-3.png) | [Bild](SCREENSHOTS/ui4/en/fm-options-3.png) |
| fm-options-4 | [Bild](SCREENSHOTS/ui4/de/fm-options-4.png) | [Bild](SCREENSHOTS/ui4/en/fm-options-4.png) |
| fm-main | [Bild](SCREENSHOTS/ui4/de/fm-main.png) | [Bild](SCREENSHOTS/ui4/en/fm-main.png) |
| fm-properties | [Bild](SCREENSHOTS/ui4/de/fm-properties.png) | [Bild](SCREENSHOTS/ui4/en/fm-properties.png) |
| fm-copy | [Bild](SCREENSHOTS/ui4/de/fm-copy.png) | [Bild](SCREENSHOTS/ui4/en/fm-copy.png) |
| fm-move | [Bild](SCREENSHOTS/ui4/de/fm-move.png) | [Bild](SCREENSHOTS/ui4/en/fm-move.png) |
| fm-rename | [Bild](SCREENSHOTS/ui4/de/fm-rename.png) | [Bild](SCREENSHOTS/ui4/en/fm-rename.png) |
| fm-create-folder | [Bild](SCREENSHOTS/ui4/de/fm-create-folder.png) | [Bild](SCREENSHOTS/ui4/en/fm-create-folder.png) |
| fm-create-file | [Bild](SCREENSHOTS/ui4/de/fm-create-file.png) | [Bild](SCREENSHOTS/ui4/en/fm-create-file.png) |
| fm-select | [Bild](SCREENSHOTS/ui4/de/fm-select.png) | [Bild](SCREENSHOTS/ui4/en/fm-select.png) |
| fm-deselect | [Bild](SCREENSHOTS/ui4/de/fm-deselect.png) | [Bild](SCREENSHOTS/ui4/en/fm-deselect.png) |
| fm-delete | [Bild](SCREENSHOTS/ui4/de/fm-delete.png) | [Bild](SCREENSHOTS/ui4/en/fm-delete.png) |
| fm-comment | [Bild](SCREENSHOTS/ui4/de/fm-comment.png) | [Bild](SCREENSHOTS/ui4/en/fm-comment.png) |
| fm-about | [Bild](SCREENSHOTS/ui4/de/fm-about.png) | [Bild](SCREENSHOTS/ui4/en/fm-about.png) |
| fm-history | [Bild](SCREENSHOTS/ui4/de/fm-history.png) | [Bild](SCREENSHOTS/ui4/en/fm-history.png) |
| fm-property-value | [Bild](SCREENSHOTS/ui4/de/fm-property-value.png) | [Bild](SCREENSHOTS/ui4/en/fm-property-value.png) |
| browse-archive | [Bild](SCREENSHOTS/ui4/de/browse-archive.png) | [Bild](SCREENSHOTS/ui4/en/browse-archive.png) |
| browse-extract | [Bild](SCREENSHOTS/ui4/de/browse-extract.png) | [Bild](SCREENSHOTS/ui4/en/browse-extract.png) |
| browse-editor | [Bild](SCREENSHOTS/ui4/de/browse-editor.png) | [Bild](SCREENSHOTS/ui4/en/browse-editor.png) |

Zusätzliche Aufnahmen: [Installer mit GNOME-Hinweis](SCREENSHOTS/ui4/installer-remove-de.png), [Installationsfehler](SCREENSHOTS/ui4/installer-failure-notice-de.png), [Download bleibt erhalten](SCREENSHOTS/ui4/installer-retain-on-error-notice-de.png), [UI3-Migration](SCREENSHOTS/ui4/migration-managed-fm-de.png), [Nemo-Menü](SCREENSHOTS/ui4/nemo-menu-de.png). Im Nemo-Test fehlen die Systemübersetzungen des Dateimanagers selbst; die von 7-Zip gelieferten Aktionsnamen sind deutsch.

Vorher-Aufnahmen aus diesem Arbeitsschritt: [Linkdialog](SCREENSHOTS/ui4/before/link.png), [Prüfsummen](SCREENSHOTS/ui4/before/hash-results.png), [Komprimierungsoptionen](SCREENSHOTS/ui4/before/compression-options.png), [Speicherabfrage](SCREENSHOTS/ui4/before/memory.png).
