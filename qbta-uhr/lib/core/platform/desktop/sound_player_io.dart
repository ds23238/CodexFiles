import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';

import '../../../features/settings/domain/sounds.dart';

/// Tonwiedergabe auf dem Desktop mit optional ansteigender Lautstärke.
///
/// Linux: Die GStreamer-Anbindung von audioplayers beendet bei unvollständiger
/// GStreamer-Installation (z. B. ohne `gst-plugins-good`) oder nicht
/// verfügbarem Audiogerät die ganze App mit einer nativen Ausnahme – für einen
/// Wecker inakzeptabel. Daher spielt [CliSound] die Klänge über `pw-play`,
/// `paplay` oder `aplay` in einem eigenen Prozess ab; GStreamer dient nur als
/// letzte Möglichkeit, wenn keines dieser Programme vorhanden ist.
class SoundPlayer {
  AudioPlayer? _player;
  Timer? _ramp;
  CliSound? _cli;

  Future<void> play(String soundId, {double volume = 1, Duration gradual = Duration.zero, bool loop = true}) async {
    await stop();
    if (soundId == Sounds.silent) return;
    if (Platform.isLinux) {
      final cli = CliSound.find();
      if (cli != null) {
        _cli = cli;
        // Läuft in Schleife bis stop(); nicht abwarten.
        unawaited(cli.start(_linuxFile(soundId), volume: volume, gradual: gradual, loop: loop));
        return;
      }
      stderr.writeln('QBTA Uhr: kein Abspielprogramm (pw-play, paplay, aplay) gefunden, nutze GStreamer');
    }
    final source = _source(soundId);
    final player = _player = AudioPlayer();
    await player.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.stop);
    await player.setAudioContext(AudioContext());
    if (gradual > Duration.zero) {
      const steps = 30;
      var step = 0;
      await player.setVolume(volume / steps);
      _ramp = Timer.periodic(gradual ~/ steps, (t) {
        step++;
        unawaited(player.setVolume(volume * step / steps));
        if (step >= steps) t.cancel();
      });
    } else {
      await player.setVolume(volume);
    }
    await player.play(source);
  }

  Source _source(String soundId) {
    final builtin = Sounds.builtinAsset(soundId);
    if (builtin != null) return AssetSource(builtin);
    final path = Sounds.filePath(soundId);
    if (path != null && File(path).existsSync()) return DeviceFileSource(path);
    return AssetSource(Sounds.builtinAsset(Sounds.fallback)!);
  }

  /// Datei des Klangs; mitgelieferte Klänge liegen im Programmordner.
  String _linuxFile(String soundId) {
    final path = Sounds.filePath(soundId);
    if (path != null && File(path).existsSync()) return path;
    final asset = Sounds.builtinAsset(soundId) ?? Sounds.builtinAsset(Sounds.fallback)!;
    return bundledAssetPath(Platform.resolvedExecutable, asset);
  }

  Future<void> stop() async {
    _ramp?.cancel();
    _ramp = null;
    _cli?.stop();
    _cli = null;
    final p = _player;
    _player = null;
    if (p != null) {
      await p.stop();
      await p.dispose();
    }
  }

  Future<void> dispose() => stop();
}

/// Pfad eines mitgelieferten Assets (relativ zu `assets/`) im Programmordner
/// der Linux-Version.
String bundledAssetPath(String executable, String asset) =>
    '${File(executable).parent.path}/data/flutter_assets/assets/$asset';

/// Wiedergabe über ein Kommandozeilenprogramm (Linux).
class CliSound {
  CliSound(this.tool, this.executable);

  final String tool;
  final String executable;
  Process? _process;
  bool _stopped = false;

  /// In dieser Reihenfolge: PipeWire, PulseAudio, ALSA.
  static const List<String> tools = ['pw-play', 'paplay', 'aplay'];

  static CliSound? find({Map<String, String>? env, bool Function(String path)? exists}) {
    final path = (env ?? Platform.environment)['PATH'] ?? '/usr/bin:/bin';
    final isFile = exists ?? (p) => File(p).existsSync();
    for (final tool in tools) {
      for (final dir in path.split(':')) {
        if (dir.isEmpty) continue;
        final candidate = '$dir/$tool';
        if (isFile(candidate)) return CliSound(tool, candidate);
      }
    }
    return null;
  }

  /// Argumente für eine Wiedergabe mit Lautstärke 0…1 (aplay kennt keine).
  static List<String> argsFor(String tool, String file, double volume) => switch (tool) {
    'pw-play' => ['--volume=${volume.clamp(0, 1).toStringAsFixed(2)}', file],
    'paplay' => ['--volume=${(volume.clamp(0, 1) * 65536).round()}', file],
    _ => ['-q', file],
  };

  /// Spielt [file] ab, bei [loop] wiederholt bis [stop]. Ansteigende
  /// Lautstärke wird je Durchlauf erhöht.
  Future<void> start(String file, {double volume = 1, Duration gradual = Duration.zero, bool loop = true}) async {
    final started = DateTime.now();
    while (!_stopped) {
      final elapsed = DateTime.now().difference(started);
      final factor = gradual > Duration.zero ? (elapsed.inMilliseconds / gradual.inMilliseconds).clamp(0.1, 1.0) : 1.0;
      try {
        final p = _process = await Process.start(executable, argsFor(tool, file, volume * factor));
        if (_stopped) p.kill();
        final code = await p.exitCode;
        if (code != 0 && !_stopped) {
          stderr.writeln('QBTA Uhr: $tool beendet mit Code $code');
          return;
        }
      } on ProcessException catch (e) {
        stderr.writeln('QBTA Uhr: $tool nicht startbar: $e');
        return;
      }
      if (!loop) return;
    }
  }

  void stop() {
    _stopped = true;
    _process?.kill();
  }
}
