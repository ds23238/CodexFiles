import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/core/platform/desktop/sound_player.dart';

void main() {
  test('Ersatzweg wählt pw-play vor paplay vor aplay', () {
    final present = {'/usr/bin/paplay', '/usr/bin/aplay', '/opt/pw/pw-play'};
    final found = CliSound.find(env: {'PATH': '/usr/bin:/opt/pw'}, exists: present.contains);
    expect(found?.executable, '/opt/pw/pw-play');
    expect(CliSound.find(env: {'PATH': '/usr/bin'}, exists: present.contains)?.tool, 'paplay');
    expect(CliSound.find(env: {'PATH': '/usr/bin'}, exists: (_) => false), isNull);
  });

  test('Lautstärke-Argumente je Programm', () {
    expect(CliSound.argsFor('pw-play', '/a.wav', 0.5), ['--volume=0.50', '/a.wav']);
    expect(CliSound.argsFor('paplay', '/a.wav', 0.5), ['--volume=32768', '/a.wav']);
    expect(CliSound.argsFor('aplay', '/a.wav', 0.5), ['-q', '/a.wav']);
  });

  test('Mitgelieferte Klänge liegen im Programmordner', () {
    expect(
      bundledAssetPath('/tmp/.mount_x/usr/lib/qbta-uhr/qbta_uhr', 'sounds/puls.wav'),
      '/tmp/.mount_x/usr/lib/qbta-uhr/data/flutter_assets/assets/sounds/puls.wav',
    );
  });
}
