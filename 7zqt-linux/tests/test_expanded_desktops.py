"""Actual generated configurations, ownership boundaries, and argv round trips."""
import configparser
import json
import os
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile
import unittest
from unittest import mock
import xml.etree.ElementTree as ET

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'integration'))
import install
import desktops
import shared_actions


class ExpandedDesktopTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory(); self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name);self.data=self.root/'data % with spaces'
        self.config=self.root/'config';self.binary=self.root/'bin'/"7zqt % 'quote"
        self.binary.parent.mkdir();self.binary.write_text('#!/bin/sh\nexit 0\n');self.binary.chmod(0o755)
        patch=mock.patch.dict(os.environ,{'XDG_DATA_HOME':str(self.data),'XDG_CONFIG_HOME':str(self.config)})
        patch.start();self.addCleanup(patch.stop)
        patch=mock.patch.object(install,'refresh_kde');patch.start();self.addCleanup(patch.stop)

    def setup_all(self):
        return install.install(None,self.binary,False,managers=desktops.MANAGERS)

    def test_all_adapters_install_repeat_and_remove_keep_personal_actions(self):
        xml=self.config/'Thunar/uca.xml';xml.parent.mkdir(parents=True)
        xml.write_text('<actions><!--personal--><action><name>My action</name><command>echo hello</command></action></actions>')
        ron=self.config/'cosmic/com.system76.CosmicFiles/v1/context_actions';ron.parent.mkdir(parents=True)
        ron.write_text('[ (name: "Personal, [action]", selection: Any, confirm: true, steps: ["echo hello"]), ]')
        self.setup_all(); first_xml=xml.read_bytes();first_ron=ron.read_bytes()
        self.setup_all()
        self.assertEqual(xml.read_bytes(),first_xml);self.assertEqual(ron.read_bytes(),first_ron)
        self.assertTrue((self.data/'caja-python/extensions/sevenzip_qt.py').is_file())
        self.assertEqual(len(list((self.data/'file-manager/actions').glob('7zqt-*.desktop'))),12)
        self.assertEqual(len(ET.fromstring(xml.read_bytes()).findall('action')),13)
        self.assertEqual(len(shared_actions.ron_entries(ron.read_text())),13)
        install.uninstall()
        self.assertEqual(ET.fromstring(xml.read_bytes()).find('action/name').text,'My action')
        self.assertIn('<!--personal-->',xml.read_text())
        self.assertEqual(len(shared_actions.ron_entries(ron.read_text())),1)
        self.assertIn('Personal, [action]',ron.read_text())
        self.assertFalse((self.data/'caja-python/extensions/sevenzip_qt.py').exists())

    def test_modified_shared_action_blocks_before_other_files_change(self):
        for manager,rel in [('thunar','Thunar/uca.xml'),('cosmic','cosmic/com.system76.CosmicFiles/v1/context_actions')]:
            with self.subTest(manager=manager):
                install.install(None,self.binary,False,managers=[manager])
                path=self.config/rel;path.write_text(path.read_text().replace('Add to archive','Personal changed action'))
                original=path.read_bytes()
                with self.assertRaises(ValueError):self.setup_all()
                with self.assertRaises(ValueError):install.uninstall()
                self.assertEqual(path.read_bytes(),original)
                self.assertFalse((self.data/'kio/servicemenus/7zqt-compress.desktop').exists())
                # Restore only this fixture to permit the next subtest.
                path.write_text(path.read_text().replace('Personal changed action','Add to archive'))
                install.uninstall()

    def test_shared_symlink_and_malformed_config_are_preserved(self):
        target=self.config/'Thunar/uca.xml';target.parent.mkdir(parents=True)
        external=self.root/'external';external.write_text('<actions/>');target.symlink_to(external)
        with self.assertRaises(ValueError):self.setup_all()
        self.assertEqual(external.read_text(),'<actions/>')
        target.unlink();target.write_text('<broken>')
        with self.assertRaises(ValueError):self.setup_all()
        self.assertFalse((self.data/'kio/servicemenus/7zqt-compress.desktop').exists())

    def test_pcmanfm_and_thunar_commands_preserve_literal_arguments(self):
        self.setup_all()
        parser=configparser.ConfigParser(interpolation=None)
        parser.read(self.data/'file-manager/actions/7zqt-add-zip.desktop')
        command=parser['X-Action-Profile default']['Exec']
        # Desktop string unescape followed by field-code expansion and GLib argv parsing.
        command=command.replace('\\\\','\\').replace('%%','%')
        self.assertTrue(command.endswith(' %U'))
        prefix=shlex.split(command)[:-1]
        self.assertEqual(prefix,['/usr/bin/env','python3',str(self.data/'7zqt/bridge.py'),'--binary',str(self.binary),'add-zip'])
        xml=ET.parse(self.config/'Thunar/uca.xml')
        action=next(e for e in xml.getroot() if e.findtext('unique-id')=='7zqt-add-zip')
        self.assertEqual(shlex.split(action.findtext('command').replace('%%','%'))[:-1],prefix)
        # Run the actual adapter command, not a shell, against a recording executable.
        log=self.root/'args.json'
        self.binary.write_text('#!/usr/bin/env python3\nimport json,sys\nfrom pathlib import Path\nPath('+repr(str(log))+').write_text(json.dumps(sys.argv[1:]))\n')
        names=[self.root/"a ' $() %.txt",self.root/'-switch.txt']
        for path in names:path.write_text('fixture')
        subprocess.run([*prefix,*(path.as_uri() for path in names)],check=True)
        args=json.loads(log.read_text())
        self.assertIn(names[0].name,args);self.assertIn('./'+names[1].name,args)

    def test_auto_detection_uses_host_path_and_multiple_managers(self):
        with mock.patch.object(desktops.shutil,'which',side_effect=lambda program,**kw: '/bin/'+program if program in ('dolphin','pcmanfm-qt','cosmic-files') else None):
            self.assertEqual(desktops.selected_managers('auto'),('dolphin','pcmanfm-qt','cosmic'))
        with self.assertRaises(ValueError):desktops.selected_managers('invented')

    def test_caja_adapter_import_is_generated_for_its_api(self):
        self.setup_all();text=(self.data/'caja-python/extensions/sevenzip_qt.py').read_text()
        self.assertIn("gi.require_version('Caja', '2.0')",text)
        self.assertNotIn('Nautilus',text)
        compile(text,'caja-provider','exec')

    def test_ron_strings_nested_comments_and_invalid_input(self):
        entries=shared_actions.ron_entries('/*a /*b*/ c*/ [ (name:"x, [y]", steps:["echo \\\"hi\\\""]), // note\n (name:"z"), ]')
        self.assertEqual(len(entries),2)
        for bad in ('[(', '{}', '[()] trailing', '[/* open'):
            with self.assertRaises(ValueError):shared_actions.ron_entries(bad)
