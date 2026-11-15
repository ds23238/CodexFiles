#!/usr/bin/env python3
"""Validate real native artifacts: permissions, ELF architecture and install data."""
import io
from pathlib import Path
import subprocess
import sys
import tarfile


def check_archive(archive, arch, deb):
    names=set(); machines={}
    for member in archive:
        name=member.name.removeprefix('./').rstrip('/')
        assert not member.mode & 0o022, (name, oct(member.mode), 'group/world writable')
        names.add(name)
        if member.isfile() and name.startswith('usr/bin/'):
            data=archive.extractfile(member).read()
            if data.startswith(b'\x7fELF'):
                assert data[4:6] == b'\x02\x01', (name,'expected 64-bit little-endian ELF')
                machines[name]=int.from_bytes(data[18:20],'little')
    for name in ('7zqt','7zqt_fm','7zqt-cli' if deb else '7zz'):
        path='usr/bin/'+name
        assert machines.get(path)==(183 if arch=='arm64' else 62),(path,machines)
    if deb:assert 'usr/bin/7zz' not in names, 'Would conflict with official 7zip package'
    for name in ('usr/bin/7zqt-integrate','usr/share/7zqt/Lang/de.txt',
                 'usr/share/7zqt/integration/shared_actions.py',
                 'usr/share/applications/org.7zqt.linux.desktop',
                 'usr/share/icons/hicolor/scalable/apps/org.7zqt.linux.svg'):
        assert name in names, name


root=Path(sys.argv[1])
for arch in ('amd64','arm64'):
    deb=next(root.glob('*_'+arch+'.deb'))
    tar=next(root.glob('*-'+arch+'.tar.xz'))
    data=subprocess.check_output(['dpkg-deb','--fsys-tarfile',str(deb)])
    with tarfile.open(fileobj=io.BytesIO(data),mode='r:') as archive:
        check_archive(archive,arch,True)
    control=subprocess.check_output(['dpkg-deb','-f',str(deb),'Architecture','Depends'],text=True)
    assert 'Architecture: '+arch in control and 'libqt6widgets6' in control, control
    with tarfile.open(tar) as archive:check_archive(archive,arch,False)
    print('PASS '+arch+': native package layouts, permissions, dependencies, ELF architecture')
