"""Filesystem safety and clean re-entry for the relocation launcher."""
import os
from pathlib import Path
import sys
import tempfile
import unittest

INTEGRATION = Path(__file__).resolve().parents[1] / 'integration'
sys.path.insert(0, str(INTEGRATION))
import launch
import install


class LauncherTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.source = self.root / 'Download ä.AppImage'
        self.source.write_bytes(b'verified appimage fixture')
        self.source.chmod(0o755)
        self.target = self.root / 'state/7zqt.AppImage'
        install.packaged_copy(self.source, self.target)
        self.original = self.source.lstat()

    def test_remove_only_verified_download(self):
        launch.remove_verified_download(self.source, self.target, self.original)
        self.assertFalse(self.source.exists())
        self.assertEqual(self.target.read_bytes(), b'verified appimage fixture')

    def test_managed_image_cannot_be_removed_as_download(self):
        with self.assertRaises(ValueError):
            launch.remove_verified_download(self.target, self.target, self.target.lstat())
        self.assertTrue(self.target.exists())

    def test_replaced_download_is_preserved(self):
        self.source.unlink()
        self.source.write_bytes(b'a different file')
        with self.assertRaises(ValueError):
            launch.remove_verified_download(self.source, self.target, self.original)
        self.assertEqual(self.source.read_bytes(), b'a different file')

    def test_symlink_download_is_preserved(self):
        self.source.unlink()
        self.source.symlink_to(self.target)
        with self.assertRaises(ValueError):
            launch.remove_verified_download(self.source, self.target, self.source.lstat())
        self.assertTrue(self.source.is_symlink())
        self.assertTrue(self.target.exists())

    def test_changed_installed_copy_prevents_removal(self):
        self.target.write_bytes(b'changed')
        with self.assertRaises(ValueError):
            launch.remove_verified_download(self.source, self.target, self.original)
        self.assertTrue(self.source.exists())

    def test_reentry_removes_old_mount_environment(self):
        old = dict(os.environ)
        self.addCleanup(lambda: (os.environ.clear(), os.environ.update(old)))
        os.environ.update(APPDIR='/old', APPIMAGE='/download', PYTHONHOME='/old/usr',
            LD_LIBRARY_PATH='/old/usr/lib', QT_PLUGIN_PATH='/old/plugins',
            PATH='/old/usr/bin:/usr/bin', XDG_DATA_DIRS='/old/usr/share:/usr/share',
            QT_QPA_PLATFORM='wayland', DISPLAY=':91')
        env = launch.clean_environment(Path('/old'))
        for key in ('APPDIR','APPIMAGE','PYTHONHOME','LD_LIBRARY_PATH','QT_PLUGIN_PATH'):
            self.assertNotIn(key, env)
        self.assertEqual(env['PATH'], '/usr/bin')
        self.assertEqual(env['XDG_DATA_DIRS'], '/usr/share')
        self.assertEqual(env['QT_QPA_PLATFORM'], 'wayland')
        self.assertEqual(env['DISPLAY'], ':91')
