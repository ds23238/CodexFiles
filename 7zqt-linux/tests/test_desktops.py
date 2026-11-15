"""Cross-desktop plans and migration from the actual preceding installer."""
import importlib.util
import json
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT / 'integration'))
import install
import legacy
import launch

spec=importlib.util.spec_from_file_location('ui3_installer_fixture', ROOT / 'tests/fixtures/ui3/install.py')
old=importlib.util.module_from_spec(spec)
spec.loader.exec_module(old)

class DesktopTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name)
        self.home=self.root/'data ä % with space'
        self.env=mock.patch.dict(os.environ,{'XDG_DATA_HOME':str(self.home)})
        self.env.start();self.addCleanup(self.env.stop)
        for module in (install,old):
            patch=mock.patch.object(module,'refresh_kde')
            patch.start();self.addCleanup(patch.stop)
        self.download=self.root/'download.AppImage'
        self.download.write_bytes(b'#!/bin/sh\nexit 0\n')
        self.download.chmod(0o755)

    def test_fresh_install_writes_all_file_manager_adapters(self):
        install.install(self.download,None,False)
        state=self.home/'7zqt'
        data=json.loads((state/'desktop.json').read_text().split('\n',1)[1])
        self.assertEqual(data['command'],[str(state/'7zqt.AppImage'),'--appimage-extract-and-run','--7zqt-action'])
        self.assertEqual(len(data['actions']),len(install.COMPRESSION+install.EXTRACT))
        self.assertTrue((self.home/'nautilus-python/extensions/sevenzip_qt.py').is_file())
        for key,*_ in install.COMPRESSION+install.EXTRACT:
            text=(self.home/'nemo/actions'/('7zqt-'+key+'.nemo_action')).read_text()
            self.assertIn('UriScheme=file',text)
            self.assertIn(' %F\n',text)
            self.assertNotIn('/bin/sh',text)
        install.uninstall()
        self.assertFalse((self.home/'nautilus-python/extensions/sevenzip_qt.py').exists())
        self.assertFalse(list((self.home/'nemo/actions').glob('7zqt-*')))

    def test_desktop_icon_identity_upgrade_and_owned_uninstall(self):
        install.install(self.download,None,False)
        icons=self.home/'icons/hicolor/scalable/apps'
        self.assertEqual((icons/'org.7zqt.linux.svg').read_bytes(),
                         (icons/'7zqt.svg').read_bytes())
        desktop=self.home/'applications/org.7zqt.linux.desktop'
        self.assertIn('Icon=org.7zqt.linux\n',desktop.read_text())
        # Reproduce UI4's old launcher and absent identity-named icon.
        desktop.write_text(desktop.read_text().replace('Icon=org.7zqt.linux','Icon=7zqt'))
        (icons/'org.7zqt.linux.svg').unlink()
        install.install(self.download,None,False)
        self.assertTrue((icons/'org.7zqt.linux.svg').is_file())
        self.assertIn('Icon=org.7zqt.linux\n',desktop.read_text())
        install.uninstall()
        self.assertFalse((icons/'org.7zqt.linux.svg').exists())
        self.assertFalse((icons/'7zqt.svg').exists())

    def test_foreign_identity_icon_blocks_install_and_uninstall(self):
        icons=self.home/'icons/hicolor/scalable/apps'
        icons.mkdir(parents=True)
        path=icons/'org.7zqt.linux.svg'
        path.write_text('foreign icon')
        with self.assertRaises(ValueError):install.install(self.download,None,False)
        self.assertFalse((self.home/'7zqt/7zqt.AppImage').exists())
        self.assertEqual(path.read_text(),'foreign icon')
        path.unlink()
        install.install(self.download,None,False)
        path.write_text('foreign icon')
        with self.assertRaises(ValueError):install.uninstall()
        self.assertTrue((self.home/'7zqt/7zqt.AppImage').is_file())
        self.assertEqual(path.read_text(),'foreign icon')

    def test_foreign_nautilus_extension_blocks_before_menu_writes(self):
        path=self.home/'nautilus-python/extensions/sevenzip_qt.py'
        path.parent.mkdir(parents=True);path.write_text('foreign extension')
        with self.assertRaises(ValueError):install.install(self.download,None,False)
        self.assertEqual(path.read_text(),'foreign extension')
        self.assertFalse((self.home/'7zqt/7zqt.AppImage').exists())
        self.assertFalse((self.home/'kio/servicemenus/7zqt-compress.desktop').exists())

    def test_foreign_nemo_action_is_preserved_on_uninstall(self):
        install.install(self.download,None,False)
        path=self.home/'nemo/actions/7zqt-add-dialog.nemo_action'
        path.write_text('foreign action')
        with self.assertRaises(ValueError):install.uninstall()
        self.assertEqual(path.read_text(),'foreign action')
        self.assertTrue((self.home/'7zqt/7zqt.AppImage').exists())

    def test_real_previous_installer_migrates_to_neutral_paths(self):
        old.install(self.download,None,False)
        foreign=self.home/'kio/servicemenus/personal.desktop';foreign.write_text('personal')
        install.install(self.download,None,False)
        self.assertFalse((self.home/'7zqt-plasma6/7zqt.AppImage').exists())
        self.assertFalse((self.home/'applications/7zqt-plasma6.desktop').exists())
        self.assertTrue((self.home/'applications/org.7zqt.linux.desktop').is_file())
        self.assertEqual(foreign.read_text(),'personal')
        self.assertFalse((self.home/'kio/servicemenus/7zqt-plasma6-compress.desktop').exists())
        self.assertIn(str(self.home/'7zqt/7zqt.AppImage').replace('%','%%'),(self.home/'kio/servicemenus/7zqt-compress.desktop').read_text())

    def test_running_previous_image_is_retained_until_explicit_removal(self):
        old.install(self.download,None,False)
        running=self.home/'7zqt-plasma6/7zqt.AppImage'
        original=running.lstat()
        install.install(running,None,False)
        self.assertTrue(running.is_file())
        launch.remove_verified_download(running,self.home/'7zqt/7zqt.AppImage',original)
        legacy.cleanup_source_receipt(self.home,running)
        self.assertFalse(running.exists())
        self.assertFalse(running.with_suffix('.sha256').exists())
        self.assertTrue((self.home/'7zqt/7zqt.AppImage').is_file())

    def test_explicitly_kept_legacy_download_survives_subsequent_launch(self):
        old.install(self.download,None,False)
        running=self.home/'7zqt-plasma6/7zqt.AppImage'
        install.install(running,None,False)
        legacy.remember_kept_source(self.home,running,install.atomic_text,install.sha256)
        install.install(self.home/'7zqt/7zqt.AppImage',None,False)
        self.assertTrue(running.exists())
        self.assertTrue(running.with_suffix('.sha256').exists())

    def test_changed_previous_image_blocks_migration_without_deletion(self):
        old.install(self.download,None,False)
        image=self.home/'7zqt-plasma6/7zqt.AppImage'
        image.write_bytes(b'changed')
        with self.assertRaises(ValueError):install.install(self.download,None,False)
        self.assertEqual(image.read_bytes(),b'changed')
        self.assertFalse((self.home/'7zqt/7zqt.AppImage').exists())
        self.assertTrue((self.home/'kio/servicemenus/7zqt-plasma6-compress.desktop').exists())

    def test_source_build_provider_command_keeps_argv_separate(self):
        install.install(None,self.download,False)
        data=json.loads((self.home/'7zqt/desktop.json').read_text().split('\n',1)[1])
        self.assertEqual(data['command'],['/usr/bin/env','python3',str(self.home/'7zqt/bridge.py'),'--binary',str(self.download)])
