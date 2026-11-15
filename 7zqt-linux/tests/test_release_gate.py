"""A missing desktop/security acceptance must prevent image creation."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
ROOT=Path(__file__).resolve().parents[1]
class ReleaseGateTest(unittest.TestCase):
    def test_missing_acceptance_stops_before_packaging_or_tool_downloads(self):
        with tempfile.TemporaryDirectory() as temporary:
            isolated=Path(temporary)
            for relative in ('packaging/build-appimage.sh','scripts/release-gate.py'):
                target=isolated/relative
                target.parent.mkdir(exist_ok=True)
                shutil.copyfile(ROOT/relative,target)
            result=subprocess.run(['bash',str(isolated/'packaging/build-appimage.sh'),'/nonexistent-source'],
                                  capture_output=True,text=True,timeout=15)
            self.assertEqual(result.returncode,2)
            self.assertIn('BLOCKED',result.stdout)
            self.assertNotIn('source directory',result.stderr)
