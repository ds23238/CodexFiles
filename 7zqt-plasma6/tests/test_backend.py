"""Real Qt/7-Zip engine regressions. Set SEVENZIP_BUILD to enable (no mock tools)."""
import hashlib
import importlib.util
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
import zipfile

BUILD = os.environ.get('SEVENZIP_BUILD')
ROOT = Path(__file__).resolve().parents[1]

@unittest.skipUnless(BUILD, 'SEVENZIP_BUILD not set; requires compiled Qt binaries')
class BackendTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='7zqt-real-')
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.source = self.root / 'Auswahl ä 日本語'
        self.source.mkdir()
        self.names = ['normal.txt', '-pOption', '@listfile', '100%.txt', "apostroph' quote\".txt", 'tab\tline\nname', '*.txt', 'empty']
        for i, name in enumerate(self.names):
            (self.source / name).write_bytes(b'' if name == 'empty' else bytes([i]) * 1024 + name.encode())
        (self.source / 'Unterordner').mkdir()
        (self.source / 'Unterordner/inhalt.txt').write_bytes(b'content\x00binary')
        self.build = Path(BUILD).resolve()
        self.qt = self.build / 'CPP/7zip/UI/Qt/7zqt'
        self.cli = self.build / '7zz'
        self.env = {k: v for k,v in os.environ.items() if not k.startswith('SEVENZQT_')}
        self.env.update(QT_QPA_PLATFORM='offscreen', XDG_CONFIG_HOME=str(self.root/'config'), HOME=str(self.root))

    def run_tool(self, tool, *args, env=None, good=True, cwd=None):
        result = subprocess.run([str(tool), *map(str,args)], cwd=cwd or self.root,
            env={**self.env, **(env or {})}, capture_output=True, timeout=90)
        if good:
            self.assertEqual(result.returncode, 0, result.stderr.decode(errors='replace'))
        return result

    def tree(self, path):
        return {str(f.relative_to(path)): hashlib.sha256(f.read_bytes()).hexdigest() for f in path.rglob('*') if f.is_file()}

    def archive(self, ext='7z', extra=(), dialog=False):
        arc=self.root / ('Archiv.'+ext)
        self.run_tool(self.qt, 'a', *(['-ad'] if dialog else []), '-t'+ext, '-spd', *extra, arc, '.', cwd=self.source)
        return arc

    def assert_roundtrip(self, arc, extra=()):
        self.run_tool(self.cli, 't', *extra, arc)
        output=self.root / 'unpacked'
        self.run_tool(self.qt, 'x', '-ad', *extra, '-o'+str(output), arc)
        self.assertEqual(self.tree(self.source), self.tree(output))

    def test_7z_roundtrip_special_names(self):
        self.assert_roundtrip(self.archive())

    def test_zip_roundtrip_independent_python(self):
        arc=self.archive('zip')
        self.assert_roundtrip(arc)
        with zipfile.ZipFile(arc) as z:
            self.assertIsNone(z.testzip())
            for name in self.names:
                self.assertEqual(z.read(name), (self.source/name).read_bytes())

    def test_add_dialog_7z(self):
        self.assert_roundtrip(self.archive(dialog=True))

    def test_add_dialog_respects_zip_format(self):
        self.assert_roundtrip(self.archive('zip', dialog=True))

    def test_encrypted_headers_and_wrong_password(self):
        arc=self.archive(extra=('-ptest-only', '-mhe=on'))
        failed=self.run_tool(self.cli, 'l', '-pwrong', arc, good=False)
        self.assertNotEqual(failed.returncode, 0)
        self.assertNotIn(b'normal.txt', failed.stdout)
        self.assert_roundtrip(arc, ('-ptest-only',))

    def test_zip_aes(self):
        arc=self.archive('zip', ('-ptest-only', '-mem=AES256'))
        self.assert_roundtrip(arc, ('-ptest-only',))

    def test_volumes(self):
        (self.source/'random.bin').write_bytes(os.urandom(160000))
        self.archive(extra=('-v32k',))
        arc=self.root/'Archiv.7z.001'
        self.assertTrue((self.root/'Archiv.7z.002').exists())
        self.assert_roundtrip(arc)

    def test_update(self):
        arc=self.archive()
        (self.source/'normal.txt').write_bytes(os.urandom(40000))
        self.run_tool(self.qt, 'a', '-spd', arc, '.', cwd=self.source)
        self.assert_roundtrip(arc)

    def test_cancel_does_not_delete_sources(self):
        before=self.tree(self.source)
        result=self.run_tool(self.qt, 'a', self.root/'cancel.7z', '.', cwd=self.source,
                             env={'SEVENZQT_TEST_CANCEL':'1'}, good=False)
        self.assertEqual(result.returncode,255)
        self.assertEqual(before, self.tree(self.source))

    def test_hash_methods(self):
        f=self.source/'normal.txt'
        for method in ('CRC32','SHA1','SHA256','BLAKE2SP'):
            qt=self.run_tool(self.qt, 'h', '-scrc'+method, f)
            cli=self.run_tool(self.cli, 'h', '-scrc'+method, f)
            # The real Qt hash flow prints algorithm/result pairs.
            if method == 'SHA256':
                self.assertIn(hashlib.sha256(f.read_bytes()).hexdigest().upper().encode(), qt.stdout.upper())
            self.assertTrue(qt.stdout)
            self.assertTrue(cli.stdout)

    def test_corrupt_archive_rejected(self):
        arc=self.root/'broken.zip'
        arc.write_bytes(b'PK\x03\x04garbage')
        result=self.run_tool(self.qt, 't', arc, good=False)
        self.assertNotEqual(result.returncode,0)

    def test_traversal_and_symlink_cannot_write_outside_destination(self):
        arc=self.root/'hostile.zip'
        outside=self.root/'escaped'
        output=self.root/'extract'
        with zipfile.ZipFile(arc,'w') as z:
            z.writestr('../escaped','traversal')
            z.writestr(str(outside),'absolute')
            link=zipfile.ZipInfo('link')
            link.create_system=3
            link.external_attr=(0o120777 << 16)
            z.writestr(link,'..')
            z.writestr('link/escaped','symlink traversal')
        self.run_tool(self.qt,'x','-o'+str(output),arc,good=False)
        self.assertFalse(outside.exists())
        self.assertFalse((self.root.parent/'escaped').exists())

    def test_real_bridge_literal_wildcard_collision_and_duplicate_selection(self):
        spec=importlib.util.spec_from_file_location('realbridge',ROOT/'integration/bridge.py')
        bridge=importlib.util.module_from_spec(spec);spec.loader.exec_module(bridge)
        f=self.source/'*.txt'
        paths=bridge.paths_from_dolphin([str(f),str(f)])
        self.assertEqual(len(paths),1)
        cwd,args=bridge.add_command('add-zip',paths)
        self.run_tool(self.qt,*args,cwd=cwd)
        arc=Path(args[2])
        with zipfile.ZipFile(arc) as z:
            self.assertEqual(z.namelist(),['*.txt'])
        cwd,args2=bridge.add_command('add-zip',paths)
        self.assertNotEqual(args2[2],args[2])
        self.run_tool(self.qt,*args2,cwd=cwd)
        self.run_tool(self.cli,'t',arc)

if __name__=='__main__':unittest.main(verbosity=2)
