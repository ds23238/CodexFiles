/// Privates Datenverzeichnis der App als Pfad (siehe docs/PLAN.md, Abschnitt 3):
/// * Android: interner App-Speicher
/// * Linux: `$XDG_DATA_HOME/qbta-uhr` (Standard `~/.local/share/qbta-uhr`)
/// * Windows: `%LOCALAPPDATA%\QBTA-Uhr` (nicht im Roaming-Profil)
/// * Web: leerer String (Speicherung über Browser-Mechanismen)
export 'app_paths_io.dart' if (dart.library.html) 'app_paths_web.dart';
