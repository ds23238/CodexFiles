"""Additional file-manager integrations; the archiver remains desktop-independent."""
from __future__ import annotations

import json
from pathlib import Path
import shlex
import shutil
import os


def additional_files(home: Path, state: Path, marker: str, image: Path | None,
                     binary: Path | None, actions: tuple, archive_mimes: tuple, archive_start: int, managers=None) -> list[tuple[Path,str,int]]:
    managers = set(('nautilus', 'nemo') if managers is None else managers)
    if image is not None:
        command = [str(image), '--appimage-extract-and-run', '--7zqt-action']
    else:
        command = ['/usr/bin/env', 'python3', str(state / 'bridge.py'), '--binary', str(binary)]
    rows = [(*action, index >= archive_start) for index, action in enumerate(actions)]
    # Keep the caller's compression/archive grouping explicit.
    config = {'command': command, 'archive_mimes': archive_mimes, 'actions': rows}
    files = [(state / 'desktop.json', marker + json.dumps(config, ensure_ascii=False) + '\n', 0o600)]
    template = Path(__file__).with_name('nautilus_extension.py').read_text(encoding='utf-8')
    if 'nautilus' in managers:
        files.append((home / 'nautilus-python/extensions/sevenzip_qt.py', marker + template, 0o644))
    if 'caja' in managers:
        caja = template.replace("try:\n    gi.require_version('Nautilus', '4.1')\nexcept ValueError:\n    gi.require_version('Nautilus', '4.0')", "gi.require_version('Caja', '2.0')").replace('Nautilus', 'Caja')
        files.append((home / 'caja-python/extensions/sevenzip_qt.py', marker + caja, 0o644))
    # Nemo uses GLib command-line parsing, not Desktop Entry Exec escaping.
    # Literal percent signs must still be doubled before Nemo expands its tokens.
    prefix = ' '.join(shlex.quote(arg).replace('%', '%%') for arg in command)
    prefix = prefix.replace('\\', '\\\\').replace('\n', '\\n').replace('\r', '\\r').replace('\t', '\\t')
    for index, (key, german, english, icon) in enumerate(actions):
        archive_only = index >= archive_start
        lines = [marker.rstrip(), '[Nemo Action]', 'Active=true',
                 'Name=7-Zip: ' + english, 'Name[de]=7-Zip: ' + german,
                 'Exec=' + prefix + ' ' + key + ' %F', 'Selection=notnone',
                 'Icon-Name=' + icon, 'UriScheme=file', 'Terminal=false']
        lines.append('Mimetypes=' + ';'.join(archive_mimes) + ';' if archive_only else 'Extensions=any;')
        if 'nemo' in managers:
            files.append((home / 'nemo/actions' / ('7zqt-'+key+'.nemo_action'), '\n'.join(lines)+'\n', 0o644))
        if managers & {'pcmanfm', 'pcmanfm-qt'}:
            lines = [marker.rstrip(), '[Desktop Entry]', 'Type=Action', 'Name=7-Zip: '+english,
                     'Name[de]=7-Zip: '+german, 'Icon='+icon, 'Profiles=default;',
                     '[X-Action-Profile default]', 'Name=Default', 'SelectionCount=>0',
                     'Schemes=file;', 'MimeTypes='+(';'.join(archive_mimes) if archive_only else 'all/all')+';',
                     'Exec='+prefix+' '+key+' %U']
            files.append((home/'file-manager/actions'/('7zqt-'+key+'.desktop'), '\n'.join(lines)+'\n', 0o644))
    return files


def additional_paths(home: Path, actions: tuple) -> list[Path]:
    return [home / 'caja-python/extensions/sevenzip_qt.py',
            *(home/'file-manager/actions'/('7zqt-'+action[0]+'.desktop') for action in actions),
            home / '7zqt/desktop.json', home / 'nautilus-python/extensions/sevenzip_qt.py',
            *(home / 'nemo/actions' / ('7zqt-'+action[0]+'.nemo_action') for action in actions)]


def nautilus_python_available() -> bool:
    for root in (Path('/usr/lib'), Path('/usr/lib64'), Path('/usr/local/lib')):
        for pattern in ('nautilus/extensions-*/libnautilus-python.so', '*/nautilus/extensions-*/libnautilus-python.so'):
            if any(path.is_file() for path in root.glob(pattern)):
                return True
    return False


def installation_note() -> str:
    import os
    if 'gnome' in os.environ.get('XDG_CURRENT_DESKTOP','').lower():
        if not nautilus_python_available():
            return 'Nautilus context menus require nautilus-python (often packaged as python3-nautilus). Install that system package, then restart Nautilus.'
        return 'Restart Nautilus after installation to load the new context menu entries.'
    return ''


MANAGERS = ('dolphin', 'nautilus', 'nemo', 'thunar', 'caja', 'pcmanfm-qt', 'pcmanfm', 'cosmic')


def selected_managers(value: str) -> tuple[str, ...]:
    if value == 'all': return MANAGERS
    if value == 'auto':
        commands = {'thunar': 'thunar', 'cosmic': 'cosmic-files'}
        return tuple(name for name in MANAGERS if shutil.which(commands.get(name,name),
            path=os.environ.get('SEVENZIP_HOST_PATH',os.environ.get('PATH',''))))
    names = tuple(dict.fromkeys(value.split(',')))
    if not names or any(name not in MANAGERS for name in names):
        raise ValueError('Unknown file manager selection: '+value)
    return names
