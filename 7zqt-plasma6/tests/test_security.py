"""Regression tests for user data ownership and archive selection boundaries."""
import os
from pathlib import Path
import tempfile
import unittest
from unittest import mock
from test_integration import installer, bridge


class SecurityTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.home = self.root / 'data'
        self.binary = self.root / '7zqt'
        self.binary.write_text('#!/bin/sh\nexit 0\n')
        self.binary.chmod(0o755)
        patch = mock.patch.dict(os.environ, {'XDG_DATA_HOME': str(self.home)})
        patch.start()
        self.addCleanup(patch.stop)

    def test_foreign_image_preserved_on_install_and_uninstall(self):
        saved = self.home / '7zqt-plasma6/7zqt.AppImage'
        saved.parent.mkdir(parents=True)
        saved.write_text('user data')
        for operation in (lambda: installer.install(self.binary, None, False), installer.uninstall):
            with self.assertRaises(ValueError):
                operation()
            self.assertEqual(saved.read_text(), 'user data')
        self.assertFalse((saved.parent / 'bridge.py').exists())

    def test_modified_managed_image_preserved(self):
        installer.install(self.binary, None, False)
        saved = self.home / '7zqt-plasma6/7zqt.AppImage'
        saved.write_text('replaced by user')
        with self.assertRaises(ValueError):
            installer.uninstall()
        self.assertEqual(saved.read_text(), 'replaced by user')
        self.assertTrue((self.home / 'kio/servicemenus' / installer.FILENAME_COMPRESS).exists())

    def test_foreign_menu_conflict_causes_no_partial_install(self):
        menu = self.home / 'kio/servicemenus' / installer.FILENAME_ARCHIVES
        menu.parent.mkdir(parents=True)
        menu.write_text('foreign')
        with self.assertRaises(ValueError):
            installer.install(self.binary, None, False)
        self.assertFalse((self.home / '7zqt-plasma6/7zqt.AppImage').exists())
        self.assertFalse((menu.parent / installer.FILENAME_COMPRESS).exists())

    def test_dangling_symlink_menu_is_never_replaced(self):
        menu = self.home / 'kio/servicemenus' / installer.FILENAME_COMPRESS
        menu.parent.mkdir(parents=True)
        menu.symlink_to(self.root / 'missing')
        with self.assertRaises(ValueError):
            installer.install(None, self.binary, False)
        self.assertTrue(menu.is_symlink())
        self.assertFalse((self.root / 'missing').exists())

    def test_symlink_state_directory_is_rejected(self):
        self.home.mkdir()
        foreign = self.root / 'foreign'
        foreign.mkdir()
        (self.home / '7zqt-plasma6').symlink_to(foreign, target_is_directory=True)
        with self.assertRaises(ValueError):
            installer.install(None, self.binary, False)
        self.assertEqual(list(foreign.iterdir()), [])

    def test_uninstall_preflights_all_files(self):
        installer.install(None, self.binary, False)
        menu = self.home / 'kio/servicemenus' / installer.FILENAME_ARCHIVES
        menu.write_text('user replacement')
        with self.assertRaises(ValueError):
            installer.uninstall()
        self.assertTrue((menu.parent / installer.FILENAME_COMPRESS).exists())

    def test_dot_archive_does_not_escape_parent(self):
        archive = self.root / '...zip'
        archive.write_bytes(b'')
        _, args = bridge.extraction_commands('extract-folder', [archive])[0]
        self.assertEqual(args[1], '-o' + str(self.root / 'Archiv'))

    def test_dangling_symlink_is_name_collision(self):
        (self.root / 'out.7z').symlink_to(self.root / 'missing')
        self.assertEqual(bridge.available_name(self.root, 'out', '.7z').name, 'out (1).7z')

    def test_literal_tilde_is_not_expanded(self):
        (self.root / '~').mkdir()
        f = self.root / '~/file.txt'
        f.touch()
        with mock.patch('os.getcwd', return_value=str(self.root)):
            self.assertEqual(bridge.paths_from_dolphin(['~/file.txt']), [f])

    def test_file_url_query_rejected(self):
        with self.assertRaises(ValueError):
            bridge.paths_from_dolphin([self.binary.as_uri() + '?ignored'])

    def test_wildcards_are_literal_for_add_and_hash(self):
        f = self.root / '*.txt'
        f.touch()
        for action in ('add-dialog', 'add-zip', 'hash-sha256'):
            _, args = bridge.commands_for(action, [f])[0]
            self.assertIn('-spd', args)
            self.assertNotIn('-y', args)

    def test_mixed_parents_store_relative_subtree(self):
        for name in ('left', 'right'):
            (self.root/name).mkdir()
            (self.root/name/'file.txt').touch()
        cwd,args=bridge.add_command('add-zip',[self.root/'left/file.txt', self.root/'right/file.txt'])
        self.assertEqual(cwd,self.root)
        self.assertEqual(args[-2:],['left/file.txt','right/file.txt'])

    def test_selection_across_root_fails_explicitly(self):
        with self.assertRaisesRegex(ValueError,'Wurzelordner'):
            bridge.add_command('add-zip',[Path('/tmp/file'),Path('/var/file')])

    def test_exec_escaping_preserves_desktop_line_boundaries(self):
        result = installer.escape_desktop('a\\b"c$d`e%f\ng\th')
        self.assertNotIn('\n', result)
        self.assertNotIn('\t', result)
        self.assertIn('%%', result)
        self.assertIn('\\\\\\\\', result)

if __name__ == '__main__':
    unittest.main()
