#!/usr/bin/env python3
"""Integration-level test for AppRun and automatic first-run Service Menu installation.

This runs a mock AppImage shell stub, NOT a real bundled Qt runtime.
"""
from __future__ import annotations

import os
from pathlib import Path
import shlex
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent.parent

class AppRunTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='7zqt-apprun-')
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.appdir = self.root / 'AppDir'
        self.image = self.root / '7-Zip Qt (test).AppImage'
        self.data = self.root / 'my-appdata'
        (self.appdir / 'usr/bin').mkdir(parents=True)
        (self.appdir / 'usr/share/7zqt').mkdir(parents=True)
        (self.appdir / 'usr/share/applications').mkdir(parents=True)
        (self.appdir / 'AppRun').write_bytes((ROOT / 'packaging/AppRun').read_bytes())
        (self.appdir / 'AppRun').chmod(0o755)
        for name in ('install.py','launch.py','legacy.py','desktops.py','shared_actions.py','nautilus_extension.py','bridge.py','7zqt.svg'):
            (self.appdir / 'usr/share/7zqt' / name).write_bytes((ROOT / 'integration' / name).read_bytes())
        detector = self.appdir/'usr/bin/dolphin'
        detector.write_text('#!/bin/sh\nexit 0\n'); detector.chmod(0o755)
        self.log = self.root / 'log.txt'
        for exe in ('7zqt', '7zqt_fm', '7zz'):
            path = self.appdir / 'usr/bin' / exe
            path.write_text('#!/bin/sh\nif [ "${1:-}" = --7zqt-install-prompt ]; then exit "${TEST_INSTALL_CHOICE:-10}"; fi\nprintf "%s:%s\\n" '+exe+' "$*" >> '+shlex.quote(str(self.log))+'\n')
            path.chmod(0o755)
        self.image.write_text('#!/bin/sh\nif [ "${1:-}" = --appimage-extract-and-run ]; then shift; fi\nAPPIMAGE="$0" APPDIR='+shlex.quote(str(self.appdir))+
                              ' exec '+shlex.quote(str(self.appdir / 'AppRun'))+' "$@"\n')
        self.image.chmod(0o755)
        self.env = {**os.environ, 'XDG_DATA_HOME':str(self.data), 'XDG_CONFIG_HOME':str(self.root/'config'), 'PATH':str(self.appdir/'usr/bin')+':'+os.environ['PATH'], 'QT_QPA_PLATFORM':'offscreen',
                    'APPIMAGE':str(self.image), 'APPDIR':str(self.appdir)}

    def run_image(self, *args):
        return subprocess.run([str(self.image), *args], env=self.env,
                              capture_output=True, text=True, timeout=30)

    def test_first_run_installs_and_starts_manager(self):
        out = self.run_image()
        self.assertEqual(out.returncode, 0, out.stderr)
        self.assertIn('7zqt_fm:', self.log.read_text())
        self.assertTrue((self.data / 'kio/servicemenus/7zqt-compress.desktop').exists())
        self.assertEqual((self.data / '7zqt/7zqt.AppImage').read_bytes(), self.image.read_bytes())
        self.assertTrue((self.data / 'applications/org.7zqt.linux.desktop').exists())

    def test_installer_removes_download_and_starts_managed_copy(self):
        self.env['TEST_INSTALL_CHOICE'] = '0'
        self.assertEqual(self.run_image().returncode, 0)
        self.assertFalse(self.image.exists())
        self.assertTrue((self.data / '7zqt/7zqt.AppImage').exists())
        self.assertIn('7zqt_fm:', self.log.read_text())

    def test_cancel_installer_leaves_download_and_profile_untouched(self):
        self.env['TEST_INSTALL_CHOICE'] = '20'
        self.assertEqual(self.run_image().returncode, 0)
        self.assertTrue(self.image.exists())
        self.assertFalse(self.data.exists())
        self.assertFalse(self.log.exists())

    def test_exec_dispatch_is_not_reinstalled(self):
        out = self.run_image('--7zqt-exec','7zqt','t','/tmp/archive.7z')
        self.assertEqual(out.returncode, 0, out.stderr)
        self.assertEqual(self.log.read_text().strip(), '7zqt:t /tmp/archive.7z')
        self.assertFalse((self.data / '7zqt/7zqt.AppImage').exists())

    def test_flat_fallback_and_reversal(self):
        out = self.run_image('--7zqt-install-flat')
        self.assertEqual(out.returncode, 0, out.stderr)
        d = self.data / 'kio/servicemenus/7zqt-compress.desktop'
        self.assertNotIn('X-KDE-Submenu', d.read_text())
        self.assertEqual(self.run_image().returncode, 0)
        self.assertNotIn('X-KDE-Submenu', d.read_text())
        self.assertEqual(self.run_image('--7zqt-install-submenu').returncode, 0)
        self.assertIn('X-KDE-Submenu=7-Zip', d.read_text())
        self.assertEqual(self.run_image('--7zqt-uninstall').returncode, 0)
        self.assertFalse(d.exists())
        self.assertFalse((self.data / '7zqt/7zqt.AppImage').exists())

    def test_action_dispatch_uses_bundled_binary_without_reentering_image(self):
        selected = self.root / 'file with spaces.txt'
        selected.write_text('test')
        out = self.run_image('--7zqt-action', 'hash-sha256', str(selected))
        self.assertEqual(out.returncode, 0, out.stderr)
        self.assertIn('7zqt:h -scrcSHA256 -spd ', self.log.read_text())
        self.assertFalse(self.data.exists())

    def test_reject_other_bundled_program(self):
        out = self.run_image('--7zqt-exec','rm','-rf','/tmp')
        self.assertEqual(out.returncode, 2)
        self.assertIn('Unsupported bundled program', out.stderr)

if __name__ == '__main__':
    unittest.main()
