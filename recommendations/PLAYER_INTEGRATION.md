# Lyricsfile in Audioplayern und anderen Projekten

Diese Empfehlung beschreibt eine gemeinsame Einbettung von Lyricsfile und
kompatiblen Lyrics. Sie ist ein Interoperabilitäts-Vorschlag, kein bereits
verabschiedeter Tag-Standard und keine Zusage, dass bestehende Player das neue
Feld automatisch auswerten. Es wird kein an Verso gebundener Namensraum verwendet.
Format-Quellen: [Lyricsfile](https://lrclib.net/lyricsfile) und
[Upstream-Spezifikation](https://github.com/tranxuanthang/lyricsfile).
Die Feldbelegung in diesem Dokument ist davon getrennt ein Vorschlag.

## Welche Bibliothek brauche ich?

| Aufgabe | Bibliothek |
| --- | --- |
| Lyricsfile lesen, validieren, bearbeiten und schreiben | `lyricsfile` |
| LRC/E-LRC importieren oder einen LRC-Fallback erzeugen | `lyricsbridge` (nutzt `lyricsfile`) |
| Tags, Cover oder Audio-Container lesen/schreiben | Die Tag-Bibliothek des Projekts; Verso verwendet Lofty über seinen eigenen Rust-/WASM-Audiokern |

Die beiden Lyrics-Bibliotheken implementieren die Formatlogik in Rust. Python
nutzt ctypes, Node.js/TypeScript ein N-API-Addon, Dart/Flutter nativ dart:ffi und
Browser JavaScript/TypeScript WASM. Sie sind derzeit lokale Entwicklungspakete,
nicht als fertige Registry-Pakete veröffentlicht. Audio-Tagging ist **keine**
Funktion dieser beiden Bibliotheken; das Projekt übergibt den extrahierten Text.

Quellstände und Build-Anleitungen stehen in den unabhängigen Repos
`lyricsfile` und `lyricsbridge`. In einem Verso-Checkout stellt
`python scripts/bootstrap-libraries.py` die gepinnten Quellen daneben bereit.
Nicht eigenständig dieselben Parser in jeder Sprache nachbauen: dadurch bleiben
Validierung, Zeitregeln und Warnungen zwischen Plattformen konsistent.

## Empfohlene Felder

| Container | Übliche Lyrics / LRC-Fallback | Zusätzliches vollständiges Lyricsfile |
| --- | --- | --- |
| FLAC | Vorbis-Kommentar `LYRICS`; bestehendes `UNSYNCEDLYRICS` separat beachten | Vorbis-Kommentar `LYRICSFILE` |
| MP3 / ID3v2 | `USLT` mit Sprache und Beschreibung; LRC als Textinhalt ist eine Player-Konvention | `TXXX`, Beschreibung exakt `LYRICSFILE`, Inhalt UTF-8-Lyricsfile |
| M4A / AAC | MP4-Atom `©lyr` | Freies Atom `----:org.lyricsfile:LYRICSFILE`, UTF-8-Text |

M4A hat kein beliebig benennbares nacktes Textfeld. Ein Freeform-Atom besteht
technisch aus `mean` (hier `org.lyricsfile`), `name` (`LYRICSFILE`) und `data`
(UTF-8). **Kein** erfundenes Vierzeichen-Atom `lyricsfile` schreiben und den
Namensraum nicht weglassen. `org.lyricsfile` bezeichnet hier die vorgeschlagene,
formatbezogene Konvention, unabhängig von einem bestimmten Player oder Editor.
Die Konvention ist noch nicht mit dem Lyricsfile-Upstream als offizieller Standard
abgestimmt. Player müssen das Feld ausdrücklich unterstützen.

Vorbis-Schlüssel ohne Beachtung der Groß-/Kleinschreibung lesen; kanonisch
`LYRICSFILE` schreiben. Für ID3 und MP4 ebenfalls die oben genannten Schreibweisen
verwenden. Fremde oder ältere Aliase können als zusätzliche Import-Kandidaten
angeboten werden, sollten aber nicht stillschweigend umbenannt oder gelöscht
werden. Verso liest auch ältere Felder mit `lyricsfile` im Namen und erzeugt
selbst ausschließlich die oben genannten kanonischen Felder.

Frühere M4A-Felder unter anderen Namensräumen können weiterhin gelesen und
unverändert erhalten werden. Neue Einbettungen verwenden ausschließlich
`org.lyricsfile`; vorhandene fremde Felder werden nicht automatisch umbenannt,
ersetzt oder gelöscht. Liegen mehrere Kandidaten vor, bleibt die Quellenwahl
explizit.

`LYRICSFILE` enthält den vollständigen YAML-Text einschließlich Version und
Metadaten, ohne Base64, JSON-Hülle oder zusätzlichen Header. Unbekannte
Lyricsfile-Erweiterungen bleiben im Dokument erhalten. Für ID3v2 bevorzugt
Version 2.4 mit UTF-8 schreiben; eine nötige Versionsänderung bei älteren Dateien
muss die Tag-Bibliothek verlustfrei durchführen oder ablehnen.

Beide Felder sind unabhängig. Empfehlenswert für Player-Kompatibilität ist:
**LRC im üblichen Lyrics-Feld und das vollständige Lyricsfile zusätzlich**.
Player ohne LRC-Unterstützung können dabei sichtbare Zeitmarken anzeigen; für
solche Zielgeräte sollte Plain statt LRC wählbar sein. E-LRC nur anbieten, wenn
vorhandene Wortzeiten und das Zielgerät es unterstützen. Es gibt keine allgemeine
Player-Kompatibilitätsgarantie allein durch den Feldnamen.

## Lesen und Quellen auswählen

1. Alle Kandidaten mit Herkunft erfassen: eingebettetes Lyricsfile, explizit
   geöffnete Sidecars, `USLT`/`LYRICS`/`UNSYNCEDLYRICS`/`©lyr` und gegebenenfalls
   `SYLT`. Sprache, Beschreibung und mehrere gleichnamige Einträge behalten.
2. Benutzerwahl hat Vorrang. Ohne gespeicherte Wahl ist ein **gültiges**
   kanonisches Lyricsfile ein sinnvoller erster Kandidat. Danach können
   Lyricsfile-Sidecars, zeitgestützte LRC-/E-LRC-/SYLT-Quellen und Plain folgen.
   Konflikte anzeigen; widersprechende Quellen nicht automatisch zusammenführen.
3. Lyricsfile mit `lyricsfile.parse` / `from_yaml` lesen, Fehler und Warnungen
   unterscheiden. Ist es ungültig, verständlich auf einen anderen Kandidaten
   zurückfallen und den Originalinhalt erhalten. Keine leere Datei zurückschreiben.
4. Im üblichen Lyrics-Feld den Inhalt prüfen: LRC/E-LRC über `lyricsbridge`
   importieren, unsynchronisierten Text ohne erfundene Zeiten übernehmen.
   Fehlende Titel/Interpreten können aus Track-Tags ergänzt werden; vorhandene
   Lyrics-Metadaten nur nach einer ausdrücklichen Entscheidung überschreiben.
5. Für mehrere Sprach-/Beschreibungsvarianten eine Quellenwahl anbieten. Einen
   Sprachcode wie `eng` nicht in die sichtbaren Lyrics hineinschreiben.

Sidecars sollten denselben Dateistamm wie die Audio-Datei tragen, zum Beispiel
`track.flac`, `track.lrc`, `track.lyricsfile.yaml`. Ein Browser kann Nachbardateien
nicht ohne Auswahl/Berechtigung lesen. Existierende persönliche Sidecars nicht
ungefragt ersetzen.

## Wiedergabe und Zeiten

Die Wiedergabezeit des echten Audioplayers ist die Referenz. Zeilen und Wörter
verwenden ganzzahlige Millisekunden; fürs Highlighting darf eine nächste
Startzeit als Anzeigegrenze dienen. Diese Anzeigegrenze wird nicht als neue
Endzeit exportiert. Vor dem ersten Zeitstempel keine Zeile als aktiv behaupten.
Überlappende Zeilen und explizite Endzeiten berücksichtigen; die Oberfläche kann
mehrere aktive Zeilen darstellen.

LRC-Offsets bewusst anwenden oder ignorieren; der Standard der Bibliothek ist
`reject`. Offset nicht doppelt in Parser und Player anwenden. MP3-Encoder-Delay
oder AAC-Priming nicht pauschal durch einen geratenen Versatz korrigieren.
SYLT unterscheidet Millisekunden und MPEG-Frame-Zeiten: Frame-Zeiten brauchen
eine explizite, formatkundige Umrechnung. Verso erhält sie unverändert, zeigt
sie aber nicht als geratene Millisekunden an.

## Schreiben ohne Datenverlust

- Das vollständige Lyricsfile als reichhaltiges Dokument behandeln. Einen
  LRC-Fallback daraus ableiten; nie das reduzierte LRC wieder zum alleinigen
  Original machen. Exportwarnungen zu Endzeiten, Wortzeiten, Sprache und
  Erweiterungen sichtbar machen.
- Nur explizit gewählte Felder ändern. Den gezielten USLT-Eintrag über Sprache,
  Beschreibung und stabile Eintrags-ID auswählen; weitere Varianten erhalten.
  Ein generisches `setLyrics()` kann sonst alle Varianten ersetzen.
- Ein vorhandenes einzelnes kanonisches Lyricsfile-Feld darf nach expliziter
  Exportwahl ersetzt werden. Mehrere solche Einträge nicht stillschweigend auf
  einen reduzieren. Verso bricht in diesem Fall ab und bietet Sidecars an.
- Fremde Tags, freie Felder, Binärdaten und Bilder erhalten. Cover sind einzelne
  Tag-Einträge mit Typ/Beschreibung beziehungsweise MP4-covr-Reihenfolge.
- Ohne Audio-Neukodierung in eine Kopie oder temporäre Datei schreiben, erneut
  lesen und Audio-Payload sowie geänderte und unveränderte Metadaten prüfen.
  Ein allgemeines Tag-Modell enthält nicht zwingend alle freien Containerfelder!
  Formatbezogene Daten zusätzlich prüfen. Erst danach das Ziel übernehmen.
- Ein Player muss beim bloßen Öffnen, Abspielen oder einer fehlgeschlagenen
  Lyricsfile-Validierung keine Tags schreiben.

Versos Audiokern prüft MPEG-/FLAC-Audiodaten beziehungsweise MP4-mdat-Payloads,
allgemeine Tags, Cover, freie Felder und das zusätzliche Lyricsfile nach dem
Schreiben. Bei Abweichungen scheitert der Export. Aktuelle Einschränkungen:
64 MiB Audio, AAC innerhalb M4A; keine automatische Umrechnung von SYLT mit
MPEG-Frame-Zeiten. Diese Grenzen sind Eigenschaften von Verso, nicht des
Lyricsfile-Formats oder der allgemeinen Bibliotheken.

## Kleine Integrationsbeispiele

Die Beispiele beginnen beim bereits aus einem Tag extrahierten Text. Der
jeweilige Container-Adapter schreibt die beiden zurückgegebenen Texte in die
oben genannten **verschiedenen** Felder. Warnungen gehören in die Oberfläche.

### Node.js und TypeScript

Lokale `file:`-Abhängigkeiten auf `lyricsfile/bindings/node` und
`lyricsbridge/bindings/node` einrichten und die nativen Addons bauen.

```typescript
import { parse, stringify } from 'lyricsfile';
import { toLrc } from 'lyricsbridge';

function prepareTags(lyricsfileText: string) {
  const parsed = parse(lyricsfileText); // Fehler werfen; nicht mit leerem Text ersetzen
  const fallback = toLrc(parsed.document, { enhanced: false });
  return {
    lyrics: fallback.output,
    lyricsfile: stringify(parsed.document),
    warnings: [...parsed.warnings, ...fallback.warnings],
  };
}
```

Im Browser die Imports `lyricsfile/web` und `lyricsbridge/web` verwenden und
jeweils `await init()` ausführen. Die WASM-Assets aus den gebauten Packages
mitliefern; Parsing und Konvertierung bevorzugt in einen Worker auslagern.

### Python

`bindings/python` installieren oder in `PYTHONPATH` aufnehmen; die passende
native Bibliothek über `LYRICSFILE_LIBRARY` und `LYRICSBRIDGE_LIBRARY` bereitstellen.

```python
import lyricsfile
import lyricsbridge

def prepare_tags(lyricsfile_text):
    parsed = lyricsfile.parse(lyricsfile_text)
    fallback = lyricsbridge.to_lrc(parsed['document'], enhanced=False)
    return {
        'lyrics': fallback['output'],
        'lyricsfile': lyricsfile.stringify(parsed['document']),
        'warnings': parsed['warnings'] + fallback['warnings'],
    }
```

### Rust

Die Crates als Pfadabhängigkeiten einbinden; `lyricsbridge` erwartet den
benachbarten `lyricsfile`-Quellbaum. Für Produktion Versionen/Commits pinnen.

```rust
fn prepare_tags(text: &str) -> Result<(String, String, Vec<String>), String> {
    let document = lyricsfile::from_yaml(text)?;
    // validate() liefert zusätzlich strukturierte Diagnosen für die Oberfläche.
    let fallback = lyricsbridge::to_lrc(&document, false)?;
    Ok((fallback.output, lyricsfile::to_yaml(&document)?, fallback.warnings))
}
```

### Dart / Flutter nativ

Beide `bindings/dart`-Verzeichnisse als Pfadabhängigkeiten einrichten. Rust-C-ABI-
Bibliotheken für jede Zielplattform und Architektur bauen und mitliefern.

```dart
import 'package:lyricsfile/lyricsfile.dart';
import 'package:lyricsbridge/lyricsbridge.dart';

final lf = LyricsFile(libraryPath: absoluteLyricsfileLibraryPath);
final lb = LyricsBridge(libraryPath: absoluteLyricsbridgeLibraryPath);
final parsed = lf.parse(lyricsfileText);
final fallback = lb.toLrc(parsed['document'] as Map<String, dynamic>, enhanced: false);
final standardLyrics = fallback['output'] as String;
final fullLyricsfile = lf.stringify(parsed['document'] as Map<String, dynamic>);
// parsed['warnings'] und fallback['warnings'] anzeigen, danach gezielt taggen.
```

Dart verwendet denselben Rust-Kern über FFI. Der vorhandene Dart-Adapter ist
nativ; Flutter Web braucht eine gesonderte WASM-/JS-Anbindung. Automatische
Mobile-Paketierung und Tests auf Android/iOS sind noch nicht zugesichert.

## Mindesttests für einen Player

MP3, FLAC und M4A mit gleichzeitigem LRC und Lyricsfile lesen, einmal gezielt
bearbeiten und erneut öffnen. Unicode, mehrere USLT-Sprachen/Beschreibungen,
mehrere Cover, unbekannte Tags, ungültiges Lyricsfile mit funktionierendem
Fallback und verlustbehafteten LRC-Export prüfen. Abspielen darf die Dateien
nicht ändern. Ein zweiter Schreib-Lese-Durchlauf ist besonders wichtig: ein
neues Feld schreiben zu können beweist noch nicht, dass ein späterer allgemeiner
Tag-Edit es erhält.
