import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import '../../../features/settings/domain/sounds.dart';

/// Tonwiedergabe im Web über audioplayers (HTML-Audio).
///
/// Eigene Klangdateien (`file:`) können im Web nicht gelesen werden; dann
/// ertönt der Standardklang.
class SoundPlayer {
  AudioPlayer? _player;
  Timer? _ramp;

  Future<void> play(String soundId, {double volume = 1, Duration gradual = Duration.zero, bool loop = true}) async {
    await stop();
    if (soundId == Sounds.silent) return;
    final source = AssetSource(Sounds.builtinAsset(soundId) ?? Sounds.builtinAsset(Sounds.fallback)!);
    final player = _player = AudioPlayer();
    await player.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.stop);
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

  Future<void> stop() async {
    _ramp?.cancel();
    _ramp = null;
    final p = _player;
    _player = null;
    if (p != null) {
      await p.stop();
      await p.dispose();
    }
  }

  Future<void> dispose() => stop();
}
