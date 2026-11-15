#!/usr/bin/env python3
"""Refuse packaging while required desktop/security evidence is incomplete."""
import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = ('B01','B02','B03','B04','B05','B06','B07','U01','U02','U03',
            'D01','D02','D03','PLASMA_SESSION','GNOME_SESSION','HYPRLAND_SESSION','CINNAMON_SESSION','S01','S02')

def source_digest():
    h=hashlib.sha256()
    files=[ROOT/'upstream.lock']
    for directory in ('patches','integration','packaging','scripts','tests'):
        files.extend(p for p in (ROOT/directory).rglob('*') if p.is_file() and '__pycache__' not in p.parts and p.suffix!='.pyc')
    for p in sorted(files):
        h.update(str(p.relative_to(ROOT)).encode()+b'\0'+p.read_bytes()+b'\0')
    return h.hexdigest()

def main():
    if len(sys.argv)>1 and sys.argv[1]=='--digest':
        print(source_digest());return 0
    evidence=ROOT/'docs/acceptance.json'
    if not evidence.is_file():
        print('BLOCKED: docs/acceptance.json fehlt. Keine AppImage-Erstellung.');return 2
    data=json.loads(evidence.read_text())
    failures=[]
    if data.get('source_sha256') != source_digest():failures.append('Belege gelten nicht für diesen Quellstand')
    for case in REQUIRED:
        item=data.get('checks',{}).get(case,{})
        if item.get('status')!='PASS':failures.append(case+': '+item.get('status','NOT TESTED'))
        elif not item.get('evidence') or not all((ROOT/p).is_file() for p in item['evidence']):
            failures.append(case+': Belegdateien fehlen')
    if failures:
        print('BLOCKED: keine AppImage-Erstellung.\n'+'\n'.join(failures));return 2
    print('Native prerequisites passed; AppImage runtime acceptance still required.');return 0

if __name__=='__main__':sys.exit(main())
