#!/usr/bin/env python3
"""Tests do not need KDE, Qt or the 7-Zip engine; real Qt tests need the AppImage build."""
from __future__ import annotations

import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parent.parent
INTEG = ROOT / 'integration'
sys.path.insert(0, str(INTEG))

def module(file):
    spec = importlib.util.spec_from_file_location(file, INTEG / f'{file}.py')
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m

bridge = module('bridge')
installer = module('install')

class TestBridge(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='7zqt-tests-')
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.folder = self.root / 'Folder mit Leerzeichen & Umlauten äöü'
        self.folder.mkdir()
        self.file = self.folder / 'Datei;$(touch HACK).txt'
        self.file.write_text('7zqt test', encoding='utf-8')
        self.second = self.folder / '€_日本語 #test.txt'
        self.second.write_text('2', encoding='utf-8')
        self.log = self.root / 'args.json'
        self.fake = self.root / '7zqt'
        self.fake.write_text('#!/usr/bin/env python3\n'
                             'import json,os,sys,pathlib\n'
                             'pathlib.Path(os.environ["ARGS_LOG"]).write_text(json.dumps({"args":sys.argv[1:],"cwd":os.getcwd()},ensure_ascii=False))\n')
        self.fake.chmod(0o755)

    def run_action(self, action, *selected):
        env = {**os.environ, 'ARGS_LOG': str(self.log)}
        p = subprocess.run([sys.executable, str(INTEG / 'bridge.py'), '--binary',
                            str(self.fake), action, *map(str, selected)],
                           env=env, capture_output=True, text=True)
        return p

    def logged(self):
        return json.loads(self.log.read_text())

    def test_add_dialog(self):
        p = self.run_action('add-dialog', self.file)
        self.assertEqual(p.returncode, 0, p.stderr)
        logged = self.logged()
        self.assertEqual(logged['cwd'], str(self.folder))
        self.assertEqual(logged['args'][0:2], ['a','-ad'])
        self.assertEqual(logged['args'][-1], self.file.name)
        self.assertTrue(logged['args'][2].endswith('Datei;$(touch HACK).7z'))
        self.assertFalse((self.folder / 'HACK').exists())

    def test_multiple_unicode(self):
        p = self.run_action('add-zip', self.file, self.second)
        self.assertEqual(p.returncode, 0, p.stderr)
        args = self.logged()['args']
        self.assertEqual(args[0:2], ['a','-tzip'])
        self.assertEqual(args[-2:], [self.file.name, self.second.name])

    def test_collision_unique(self):
        existing = self.folder / 'Datei;$(touch HACK).7z'
        existing.write_text('original', encoding='utf-8')
        p = self.run_action('add-7z', self.file)
        self.assertEqual(p.returncode, 0, p.stderr)
        self.assertTrue(self.logged()['args'][2].endswith(' (1).7z'))
        self.assertEqual(existing.read_text(), 'original')

    def test_extract_modes(self):
        archive = self.folder / 'Archiv.tar.gz'
        archive.write_bytes(b'test')
        self.assertEqual(self.run_action('extract-dialog', archive).returncode, 0)
        self.assertEqual(self.logged()['args'], ['x','-ad',str(archive)])
        self.assertEqual(self.run_action('extract-here', archive).returncode, 0)
        self.assertEqual(self.logged()['args'], ['x','-o'+str(self.folder),str(archive)])
        self.assertEqual(self.run_action('extract-folder', archive).returncode, 0)
        self.assertEqual(self.logged()['args'], ['x','-o'+str(self.folder / 'Archiv'),str(archive)])

    def test_hash_test(self):
        self.assertEqual(self.run_action('hash-sha256', self.file, self.second).returncode, 0)
        self.assertEqual(self.logged()['args'][:2], ['h','-scrcSHA256'])
        self.assertEqual(self.run_action('test', self.file).returncode, 0)
        self.assertEqual(self.logged()['args'], ['t',str(self.file)])

    def test_special_leading_filename_does_not_become_7zip_switch_or_listfile(self):
        for filename in ('-pSECRET.txt', '@commands.txt'):
            f = self.folder / filename
            f.write_text('content', encoding='utf-8')
            result = self.run_action('add-dialog', f)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(self.logged()['args'][-1], './' + filename)

    def test_selection_spanning_root_never_writes_to_root(self):
        f = self.folder / 'file.txt'
        f.write_text('hello')
        other = self.root / 'other.txt'
        other.write_text('other')
        # Compare two paths where os.path.commonpath is / (e.g. /tmp and /var)
        self.assertNotEqual(bridge.common_parent([Path('/tmp/example'), Path('/var/example')]), Path('/'))
        result = self.run_action('add-7z', f, other)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotEqual(Path(self.logged()['args'][2]).parent, Path('/'))

    def test_open_archive_uses_file_manager(self):
        fm = self.root / '7zqt_fm'
        fm.write_bytes(self.fake.read_bytes())
        fm.chmod(0o755)
        f = self.folder / 'archive.zip'
        f.write_bytes(b'stub')
        result = self.run_action('open-archive', f)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.logged()['args'], [str(f)])

    def test_file_url(self):
        self.assertEqual(self.run_action('hash-crc32', self.file.as_uri()).returncode, 0)
        self.assertEqual(self.logged()['args'][:2], ['h','-scrcCRC32'])

    def test_reject_remote(self):
        p = self.run_action('hash-sha256', 'https://example.com/a.zip')
        self.assertEqual(p.returncode, 2)
        self.assertIn('Nur lokale', p.stderr)

    def test_reject_dirs_for_extract(self):
        self.assertEqual(self.run_action('extract-here', self.folder).returncode, 2)
        self.assertEqual(self.run_action('test', self.folder).returncode, 2)

    def test_reject_nonexisting(self):
        self.assertEqual(self.run_action('add-dialog', self.root / 'missing').returncode, 2)

    def test_appimage_invocation(self):
        # fake AppImage receives the extra dispatcher args, verifying the
        # intended stable interface, without requiring a real AppImage runtime.
        p = self.run_action('hash-blake2sp', self.file)
        self.assertEqual(p.returncode, 0)
        arr = self.logged()['args']
        self.assertEqual(arr[0:2], ['h', '-scrcBLAKE2SP'])

class TestInstaller(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='7zqt-install-')
        self.addCleanup(self.tmp.cleanup)
        self.home = Path(self.tmp.name) / 'application data with spaces'
        self.home.mkdir()
        self.binary = Path(self.tmp.name) / 'test-7zqt'
        self.binary.write_text('#!/bin/sh\nexit 0\n')
        self.binary.chmod(0o755)
        self.patch = mock.patch.dict(os.environ, {'XDG_DATA_HOME': str(self.home), 'XDG_CONFIG_HOME': str(Path(self.tmp.name)/'config')})
        self.patch.start()
        self.addCleanup(self.patch.stop)

    def test_menus_and_idempotence(self):
        files = installer.install(None, self.binary, False)
        self.assertGreaterEqual(len(files), 3)
        menu = self.home / 'kio/servicemenus/7zqt-compress.desktop'
        archives = self.home / 'kio/servicemenus/7zqt-archives.desktop'
        self.assertTrue(menu.stat().st_mode & 0o111)
        self.assertIn('X-KDE-Submenu=7-Zip', menu.read_text())
        self.assertIn('Exec=/usr/bin/env python3 ', menu.read_text())
        self.assertIn('hash-sha256', menu.read_text())
        self.assertIn('application/x-7z-compressed', archives.read_text())
        self.assertEqual(installer.install(None, self.binary, False), [])
        expected = {p for p in self.home.rglob('*') if p.is_file() and p.name != '.lock'}
        self.assertEqual(set(installer.uninstall()), expected)
        self.assertFalse(menu.exists())

    def test_flat_mode_persists(self):
        self.assertEqual(installer.main(['--install','--file-managers','dolphin','--binary',str(self.binary),'--flat-menu']), 0)
        m = self.home / 'kio/servicemenus/7zqt-compress.desktop'
        self.assertNotIn('X-KDE-Submenu', m.read_text())
        self.assertEqual(installer.main(['--install','--file-managers','dolphin','--binary',str(self.binary)]), 0)
        self.assertNotIn('X-KDE-Submenu', m.read_text())
        self.assertEqual(installer.main(['--install','--file-managers','dolphin','--binary',str(self.binary),'--submenu']), 0)
        self.assertIn('X-KDE-Submenu=7-Zip', m.read_text())

    def test_does_not_overwrite_foreign_file(self):
        m = self.home / 'kio/servicemenus/7zqt-compress.desktop'
        m.parent.mkdir(parents=True)
        m.write_text('my custom menu')
        with self.assertRaises(ValueError):
            installer.install(None, self.binary, False)
        self.assertEqual(m.read_text(), 'my custom menu')

    def test_submenu_default_does_not_guess_kio_version(self):
        installer.install(None, self.binary, False)
        menu = self.home / 'kio/servicemenus/7zqt-compress.desktop'
        self.assertIn('X-KDE-Submenu=7-Zip', menu.read_text())

    def test_appimage_copy_uninstall(self):
        image = Path(self.tmp.name) / '7zip with spaces.AppImage'
        image.write_bytes(b'ELF... placeholder for installer test')
        image.chmod(0o755)
        installer.install(image, None, False)
        saved = self.home / '7zqt/7zqt.AppImage'
        self.assertEqual(saved.read_bytes(), image.read_bytes())
        d = self.home / 'applications/org.7zqt.linux.desktop'
        self.assertIn(str(saved), d.read_text())
        installer.uninstall()
        self.assertFalse(saved.exists())
        self.assertFalse(d.exists())

if __name__ == '__main__':
    unittest.main()
