"""Optional real GObject/Nautilus API and activation tests (no fake menu objects)."""
import importlib.util
import json
import os
from pathlib import Path
import sys
import tempfile
import time
import unittest
from unittest import mock
import zipfile

ROOT = Path(__file__).resolve().parents[1]
NATIVE = os.environ.get('SEVENZIP_GI_TESTS') == '1'
if NATIVE:
    import gi
    try:gi.require_version('Nautilus','4.1')
    except ValueError:gi.require_version('Nautilus','4.0')
    from gi.repository import Nautilus,GObject,Gio
    sys.path.insert(0,str(ROOT/'integration'))
    import install
    spec=importlib.util.spec_from_file_location('sevenzip_nautilus_provider',ROOT/'integration/nautilus_extension.py')
    provider=importlib.util.module_from_spec(spec);spec.loader.exec_module(provider)

    class FixtureInfo(GObject.GObject,Nautilus.FileInfo):
        def __init__(self,uri,mime='text/plain'):
            super().__init__();self.file=Gio.File.new_for_uri(uri);self.mime=mime
        def do_get_uri(self):return self.file.get_uri()
        def do_is_directory(self):
            path=self.file.get_path()
            return path is not None and Path(path).is_dir()
        def do_get_mime_type(self):return self.mime


@unittest.skipUnless(NATIVE,'requires real Nautilus typelib and PyGObject')
class NautilusNativeTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name)
        self.data=self.root/'data ä % with spaces'
        self.config=self.root/'config'
        patch=mock.patch.dict(os.environ,{'XDG_DATA_HOME':str(self.data),'XDG_CONFIG_HOME':str(self.config),'QT_QPA_PLATFORM':'offscreen'})
        patch.start();self.addCleanup(patch.stop)
        patch=mock.patch.object(install,'refresh_kde');patch.start();self.addCleanup(patch.stop)
        self.binary=Path(os.environ['SEVENZIP_BUILD'])/'CPP/7zip/UI/Qt/7zqt'
        install.install(None,self.binary,False)
        self.file=self.root/"literal ' quote $() %.txt";self.file.write_text('native Nautilus activation fixture')
        self.extension=provider.SevenZipQtMenuProvider()
        self.set_language('de')

    def set_language(self,choice):
        path=self.config/'7-Zip/7-Zip.ini';path.parent.mkdir(parents=True,exist_ok=True)
        path.write_text('[Options]\nLang='+choice+'\n')

    def items(self,mime='text/plain'):
        root=self.extension.get_file_items([FixtureInfo(self.file.as_uri(),mime)])[0]
        return root.props.menu.get_items()

    def test_real_menu_labels_follow_explicit_language(self):
        self.assertEqual(self.items()[0].props.label,'Zum Archiv hinzufügen …')
        self.set_language('-')
        self.assertEqual(self.items()[0].props.label,'Add to archive…')

    def test_archive_actions_are_filtered_by_real_interface_mime(self):
        self.assertEqual(len(self.items()),len(install.COMPRESSION))
        self.assertEqual(len(self.items('application/zip')),len(install.COMPRESSION+install.EXTRACT))
        self.assertEqual(self.extension.get_file_items([FixtureInfo('sftp://example.invalid/data.zip','application/zip')]),[])

    def test_corrupt_config_returns_no_menu(self):
        path=self.data/'7zqt/desktop.json'
        for payload in (install.MARKER+'{"command": 42}', '{}', ''):
            path.write_text(payload)
            self.assertEqual(self.extension.get_file_items([FixtureInfo(self.file.as_uri())]),[])

    def test_native_menu_activation_creates_real_zip_without_shell(self):
        item=next(item for item in self.items() if item.props.name.endswith('::add-zip'))
        item.activate()
        target=self.file.with_suffix('.zip')
        end=time.monotonic()+15
        while time.monotonic()<end:
            try:
                with zipfile.ZipFile(target) as archive:
                    self.assertEqual(archive.read(self.file.name),self.file.read_bytes())
                break
            except (OSError,zipfile.BadZipFile):time.sleep(.05)
        else:self.fail('native Nautilus action did not create a valid archive')
        self.assertTrue(self.file.is_file())
