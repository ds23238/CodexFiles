import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/app/desktop_shell.dart';

void main() {
  test('Autostart zeigt im AppImage auf die AppImage-Datei, nicht auf den Mount', () {
    expect(
      autostartExecutable({
        'APPIMAGE': '/home/u/Apps/QBTA_Uhr.AppImage',
      }, '/tmp/.mount_QBTAab12/usr/lib/qbta-uhr/qbta_uhr'),
      '/home/u/Apps/QBTA_Uhr.AppImage',
    );
    expect(autostartExecutable({}, '/opt/qbta-uhr/qbta_uhr'), '/opt/qbta-uhr/qbta_uhr');
  });

  test('Ein ersetztes AppImage am selben Pfad gilt als andere Programmdatei', () {
    final dir = Directory.systemTemp.createTempSync('qbta');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/QBTA_Uhr.AppImage')..writeAsStringSync('alt');
    final env = {'APPIMAGE': file.path};
    final before = instanceIdentity(env, '/tmp/.mount_a/qbta_uhr');
    expect(instanceIdentity(env, '/tmp/.mount_b/qbta_uhr'), before);
    file
      ..writeAsStringSync('neue Version')
      ..setLastModifiedSync(DateTime(2030));
    expect(instanceIdentity(env, '/tmp/.mount_c/qbta_uhr'), isNot(before));
  });
}
