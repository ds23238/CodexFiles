/// Gebündelte Klänge (selbst erzeugt, siehe tool/generate_sounds.py) und
/// eigene Tondateien.
///
/// Sound-IDs: `builtin:<name>`, `file:<absoluter Pfad im App-Verzeichnis>`
/// oder `silent`.
abstract final class Sounds {
  static const String silent = 'silent';
  static const String fallback = 'builtin:morgenrot';

  /// Name → Asset-Datei (relativ zu `assets/`).
  static const Map<String, String> builtin = {
    'morgenrot': 'sounds/morgenrot.wav',
    'lichtung': 'sounds/lichtung.wav',
    'glockenspiel': 'sounds/glockenspiel.wav',
    'puls': 'sounds/puls.wav',
    'kuechenuhr': 'sounds/kuechenuhr.wav',
    'tiefsee': 'sounds/tiefsee.wav',
  };

  static String? builtinName(String soundId) {
    if (!soundId.startsWith('builtin:')) return null;
    final name = soundId.substring(8);
    return builtin.containsKey(name) ? name : null;
  }

  static String? builtinAsset(String soundId) {
    final name = builtinName(soundId);
    return name == null ? null : builtin[name];
  }

  static String? filePath(String soundId) => soundId.startsWith('file:') ? soundId.substring(5) : null;

  static String id(String name) => 'builtin:$name';
}
