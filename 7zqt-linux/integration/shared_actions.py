"""Merge owned actions into shared Thunar XML / COSMIC RON configuration.

Receipts identify individual generated entries, never ownership of the whole
file. Modified entries block replacement; unrelated user actions are retained.
"""
from __future__ import annotations

import hashlib
import json
import os
from pathlib import Path
import re
import tempfile
import xml.etree.ElementTree as ET


def config_home() -> Path:
    return Path(os.environ.get('XDG_CONFIG_HOME') or Path.home()/'.config').expanduser().absolute()


def ron_entries(text: str) -> list[str]:
    # Tokenize enough RON to split a list without interpreting user values.
    # Preserve opaque entries, including strings and nested/block comments.
    tokens = list(re.finditer(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*|\*/|[\[\]{}(),]|[^\s]', text))
    entries = []; depth = []; start = None; outer = False; comment = 0
    for token in tokens:
        value = token.group()
        if value == '/*': comment += 1; continue
        if comment:
            if value == '*/': comment -= 1
            continue
        if value.startswith('//'): continue
        if not outer:
            if value != '[': raise ValueError('COSMIC context_actions must be a RON list')
            outer = True; depth = ['[']; continue
        if not depth: raise ValueError('Unexpected data after COSMIC action list')
        if value == ',' and depth == ['[']:
            if start is not None: entries.append(text[start:token.start()].strip()); start = None
            continue
        if value == ']' and depth == ['[']:
            if start is not None: entries.append(text[start:token.start()].strip()); start = None
            depth.pop(); continue
        if start is None: start = token.start()
        if value in ('[', '(', '{'): depth.append(value)
        elif value in (']', ')', '}'):
            if not depth or {'[':']', '(':')', '{':'}'}[depth.pop()] != value:
                raise ValueError('Invalid COSMIC action configuration')
    if not outer or depth or comment: raise ValueError('Incomplete COSMIC action configuration')
    return entries


def fingerprint(entry: str) -> str:
    # Formatting changes by the settings app do not invalidate ownership.
    tokens = re.findall(r'"(?:\\.|[^"\\])*"|[^\s,]+', entry)
    return hashlib.sha256('\0'.join(tokens).encode()).hexdigest()


def prepare(manager: str, state: Path, marker: str, command: list[str],
            actions: tuple, archive_start: int, reject_symlink, remove=False):
    config = config_home()
    target = (config/'Thunar/uca.xml' if manager == 'thunar' else
              config/'cosmic/com.system76.CosmicFiles/v1/context_actions')
    receipt = state/(manager+'-actions.json')
    for path in (target, receipt): reject_symlink(path)
    original = target.read_bytes() if target.exists() else None
    previous = []
    if receipt.exists():
        text = receipt.read_text()
        if not text.startswith(marker): raise ValueError('Foreign action receipt: '+str(receipt))
        previous = json.loads(text[len(marker):])
        if not isinstance(previous,list) or not all(isinstance(x,str) for x in previous):
            raise ValueError('Invalid action receipt: '+str(receipt))
    generated = []
    if manager == 'thunar':
        parser = ET.XMLParser(target=ET.TreeBuilder(insert_comments=True))
        try:
            tree = ET.fromstring(original or b'<actions/>', parser=parser)
        except ET.ParseError as exc:
            raise ValueError('Invalid Thunar XML; existing configuration preserved') from exc
        if tree.tag != 'actions': raise ValueError('Invalid Thunar actions root')
        entries = list(tree)
        values = [fingerprint(ET.tostring(e,encoding='unicode')) for e in entries]
        for wanted in previous:
            if wanted not in values: raise ValueError('Modified/missing managed Thunar action; configuration preserved')
        for entry,value in zip(entries,values):
            if value in previous: tree.remove(entry)
        if not remove:
            import shlex
            prefix = ' '.join(shlex.quote(x).replace('%','%%') for x in command)
            for index,(key,de,en,icon) in enumerate(actions):
                if any(e.findtext('unique-id') == '7zqt-'+key for e in tree):
                    raise ValueError('Foreign Thunar action uses a reserved 7zqt ID')
                entry = ET.SubElement(tree,'action')
                for tag,value in [('icon',icon),('name','7-Zip: '+en),
                    ('unique-id','7zqt-'+key),('command',prefix+' '+key+' %F'),
                    ('description','7-Zip Qt: '+en),
                    ('patterns','*.7z;*.zip;*.rar;*.tar;*.gz;*.bz2;*.xz;*.zst;*.iso;*.cab;*.tgz;*.txz;*.deb;*.rpm' if index>=archive_start else '*')]:
                    ET.SubElement(entry,tag).text=value
                for tag in (['other-files'] if index>=archive_start else
                            ['directories','audio-files','image-files','other-files','text-files','video-files']):
                    ET.SubElement(entry,tag)
                generated.append(fingerprint(ET.tostring(entry,encoding='unicode')))
        content = ET.tostring(tree,encoding='utf-8',xml_declaration=True)+b'\n'
    else:
        entries = ron_entries(original.decode() if original else '[]')
        values = [fingerprint(e) for e in entries]
        for wanted in previous:
            if wanted not in values: raise ValueError('Modified/missing managed COSMIC action; configuration preserved')
        entries = [e for e,v in zip(entries,values) if v not in previous]
        if not remove:
            import shlex
            for index,(key,de,en,icon) in enumerate(actions):
                step=' '.join(shlex.quote(x).replace('%','%%') for x in ['/usr/bin/env', *command])+' '+key+' %F'
                entry='(name: '+json.dumps('7-Zip: '+en,ensure_ascii=False)+', confirm: false, selection: '+('Files' if index>=archive_start else 'Any')+', steps: ['+json.dumps(step,ensure_ascii=False)+'])'
                entries.append(entry); generated.append(fingerprint(entry))
        content=('['+'\n'+''.join('    '+e+',\n' for e in entries)+']\n').encode()
    return target,original,content,receipt,marker+json.dumps(generated)+'\n'


def commit(prepared, reject_symlink, atomic_text, remove=False):
    target,original,content,receipt,receipt_text = prepared
    reject_symlink(target)
    actual = target.read_bytes() if target.exists() else None
    if actual != original: raise ValueError('Configuration changed during installation: '+str(target))
    if actual != content:
        target.parent.mkdir(parents=True,exist_ok=True)
        fd,name=tempfile.mkstemp(prefix='.7zqt-',dir=target.parent)
        try:
            with os.fdopen(fd,'wb') as handle: handle.write(content)
            os.chmod(name,(target.stat().st_mode & 0o777) if target.exists() else 0o600)
            os.replace(name,target)
        finally:
            if os.path.exists(name): os.unlink(name)
    if remove:
        receipt.unlink(missing_ok=True)
    else:
        atomic_text(receipt,receipt_text,0o600)
    return target
