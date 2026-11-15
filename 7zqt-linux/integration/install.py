#!/usr/bin/env python3
"""User-local Linux file-manager integration; idempotent, reversible.

First run from AppRun: python3 install.py --install --appimage "$APPIMAGE"
Source tree: python3 install.py --install --binary /path/to/7zqt
Remove: python3 install.py --uninstall
Workaround for broken KDE Frameworks 6.29 submenus: --flat-menu.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import fcntl
from functools import wraps
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

import legacy
from desktops import additional_files, additional_paths, selected_managers, MANAGERS
import shared_actions

IDENT = 'org.7zqt.linux'
MARKER = '# Managed by ' + IDENT + '. Do not edit this generated file.\n'
FILENAME_COMPRESS = '7zqt-compress.desktop'
FILENAME_ARCHIVES = '7zqt-archives.desktop'
FILENAME_APP = 'org.7zqt.linux.desktop'

ARCHIVE_MIMES = (
    'application/x-7z-compressed', 'application/zip', 'application/x-zip',
    'application/x-rar', 'application/vnd.rar', 'application/x-tar',
    'application/gzip', 'application/x-gzip', 'application/x-bzip2',
    'application/x-xz', 'application/x-lzma', 'application/zstd',
    'application/x-zstd', 'application/x-compressed-tar',
    'application/x-bzip-compressed-tar', 'application/x-xz-compressed-tar',
    'application/x-tarz', 'application/x-lz4', 'application/x-cpio',
    'application/vnd.debian.binary-package', 'application/x-rpm',
    'application/vnd.ms-cab-compressed', 'application/x-cab',
    'application/x-iso9660-image', 'application/x-archive',
    'application/x-arj', 'application/x-lha', 'application/x-lzh',
    'application/x-dmg', 'application/x-apple-diskimage',
)

COMPRESSION = (
    ('add-dialog', 'Zum Archiv hinzufügen …', 'Add to archive…', 'archive-insert'),
    ('add-7z', 'Zu einem 7z-Archiv hinzufügen', 'Add to 7z archive', 'application-x-7z-compressed'),
    ('add-zip', 'Zu einem ZIP-Archiv hinzufügen', 'Add to ZIP archive', 'application-zip'),
    ('hash-crc32', 'CRC SHA: CRC-32', 'CRC SHA: CRC-32', 'document-properties'),
    ('hash-sha256', 'CRC SHA: SHA-256', 'CRC SHA: SHA-256', 'document-properties'),
    ('hash-sha1', 'CRC SHA: SHA-1', 'CRC SHA: SHA-1', 'document-properties'),
    ('hash-blake2sp', 'CRC SHA: BLAKE2sp', 'CRC SHA: BLAKE2sp', 'document-properties'),
)
EXTRACT = (
    ('open-archive', 'Archiv öffnen', 'Open archive', 'document-open'),
    ('extract-dialog', 'Dateien entpacken …', 'Extract files…', 'archive-extract'),
    ('extract-here', 'Hier entpacken', 'Extract here', 'archive-extract'),
    ('extract-folder', 'In eigenen Ordner entpacken', 'Extract to folder', 'folder-extract'),
    ('test', 'Archiv testen', 'Test archive', 'dialog-ok-apply'),
)


def data_home() -> Path:
    return Path(os.environ.get('XDG_DATA_HOME') or Path.home() / '.local/share').expanduser().absolute()


def escape_desktop(value: str) -> str:
    """Desktop Entry Specification: quote a whole Exec argument, escaping \\ and \".

    A percent in a literal path needs escaping even inside quotes; avoid double
    expansion if a home dir contains '%' (rare but valid).
    """
    # Exec quoting is followed by Desktop Entry string unescaping. Backslashes
    # therefore require two escape layers (four backslashes in the file).
    quoted = ''.join(('\\' + c) if c in '\\"$`' else c for c in value)
    quoted = quoted.replace('%', '%%')
    quoted = quoted.replace('\\', '\\\\').replace('\n', '\\n').replace('\r', '\\r').replace('\t', '\\t')
    return '"' + quoted + '"'


def file_bytes(path: Path) -> bytes:
    return path.read_bytes()


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open('rb') as f:
        for block in iter(lambda: f.read(1024 * 1024), b''):
            h.update(block)
    return h.hexdigest()


def atomic_text(path: Path, content: str, mode: int) -> bool:
    reject_symlink(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists():
        old = path.read_text(encoding='utf-8')
        if old == content:
            path.chmod(mode)
            return False
        if not old.startswith(MARKER):
            raise ValueError('Verweigere Überschreiben einer fremden Datei: ' + str(path))
    fd, tempname = tempfile.mkstemp(prefix='.7zqt-', dir=path.parent)
    try:
        with os.fdopen(fd, 'w', encoding='utf-8') as handle:
            handle.write(content)
        os.chmod(tempname, mode)
        os.replace(tempname, path)
    finally:
        if os.path.exists(tempname):
            os.unlink(tempname)
    return True


def reject_symlink(path: Path) -> None:
    for component in (path, *path.parents):
        if component.is_symlink():
            raise ValueError('Symlink im verwalteten Installationspfad: ' + str(component))


def check_owned_text(path: Path, marker: str = MARKER) -> None:
    reject_symlink(path)
    if path.exists() and (not path.is_file() or not path.read_text(encoding='utf-8').startswith(marker)):
        raise ValueError('Fremde Datei nicht verändert: ' + str(path))


def image_receipt(target: Path) -> Path:
    return target.with_suffix('.sha256')


def check_owned_image(target: Path) -> None:
    reject_symlink(target)
    receipt = image_receipt(target)
    check_owned_text(receipt)
    if target.exists():
        if not receipt.is_file() or receipt.read_text() != MARKER + sha256(target) + '\n':
            raise ValueError('Fremdes oder verändertes AppImage nicht verändert: ' + str(target))


def packaged_copy(source: Path, target: Path) -> bool:
    if not source.is_file() or not os.access(source, os.X_OK):
        raise ValueError('AppImage ist nicht ausführbar: ' + str(source))
    check_owned_image(target)
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.exists() and sha256(source) == sha256(target):
        target.chmod(0o755)
        return False
    if source.resolve() == target.resolve():
        return False
    fd, tempname = tempfile.mkstemp(prefix='.7zqt-image-', dir=target.parent)
    try:
        with os.fdopen(fd, 'wb') as handle, source.open('rb') as reader:
            shutil.copyfileobj(reader, handle, 1024 * 1024)
        os.chmod(tempname, 0o755)
        os.replace(tempname, target)
        atomic_text(image_receipt(target), MARKER + sha256(target) + '\n', 0o600)
    finally:
        if os.path.exists(tempname):
            os.unlink(tempname)
    return True


def desktop_menu(title: str, actions: tuple, bridge_exec: str, flat: bool,
                 mime: str, priority: bool = True) -> str:
    action_names = ';'.join(action[0] for action in actions) + ';'
    result = [MARKER.rstrip(), '[Desktop Entry]', 'Type=Service',
              'Name=7-Zip', 'Name[de]=7-Zip', 'MimeType=' + mime,
              'Actions=' + action_names]
    if not flat:
        result.extend(['X-KDE-Submenu=' + title,
                       'X-KDE-Submenu[de]=' + title])
    if priority:
        result.append('X-KDE-Priority=TopLevel')
    result.append('X-KDE-Protocols=file')
    for key, german, english, icon in actions:
        result.extend(['', '[Desktop Action ' + key + ']',
                       'Name=' + english, 'Name[de]=' + german,
                       'Icon=' + icon,
                       f'Exec={bridge_exec} {key} %F'])
    return '\n'.join(result) + '\n'


def desktop_app(image: Path) -> str:
    return '\n'.join([MARKER.rstrip(), '[Desktop Entry]', 'Type=Application',
        'Name=7-Zip Qt', 'Name[de]=7-Zip Qt',
        'GenericName=Archive Manager', 'GenericName[de]=Archivverwaltung',
        'Comment=7-Zip archive manager with Qt interface',
        'Comment[de]=7-Zip-Archivverwaltung mit Qt-Oberfläche',
        'Terminal=false', 'Categories=Utility;Archiving;',
        'Icon=org.7zqt.linux', f'Exec={escape_desktop(str(image))} --appimage-extract-and-run %F',
        'MimeType=' + ';'.join(ARCHIVE_MIMES) + ';',
        'StartupNotify=true', 'StartupWMClass=7zqt_fm', ''])


def write_icon(icon_path: Path) -> None:
    icon_src = Path(__file__).resolve().parent / '7zqt.svg'
    check_owned_text(icon_path, '<!-- Managed by ' + IDENT + ' -->')
    if icon_src.is_file():
        # The icon file we install is intentionally non-executable SVG data.
        content = icon_src.read_text(encoding='utf-8')
        icon_path.parent.mkdir(parents=True, exist_ok=True)
        if icon_path.exists():
            old = icon_path.read_text(encoding='utf-8')
            if not old.startswith('<!-- Managed by ' + IDENT + ' -->'):
                raise ValueError('Fremdes Icon nicht überschrieben: ' + str(icon_path))
        if not icon_path.exists() or icon_path.read_text(encoding='utf-8') != content:
            icon_path.write_text(content, encoding='utf-8')


def host_environment() -> dict[str, str]:
    env = {k: v for k, v in os.environ.items() if k not in (
        'LD_LIBRARY_PATH', 'QT_PLUGIN_PATH', 'QT_QPA_PLATFORM_PLUGIN_PATH',
        'PYTHONHOME', 'PYTHONPATH')}
    for key in ('PATH','XDG_DATA_DIRS','LD_LIBRARY_PATH'):
        saved='SEVENZIP_HOST_'+key
        if saved in env:
            value=env[saved]
            if value:env[key]=value
            else:env.pop(key,None)
    return env


def refresh_kde() -> None:
    # Refresh metadata without terminating a user's file-manager session.
    env=host_environment()
    jobs=[('update-desktop-database',[str(data_home()/'applications')])]
    desktop=os.environ.get('XDG_CURRENT_DESKTOP','').lower()
    if not desktop or 'kde' in desktop:
        jobs.append(('kbuildsycoca6',['--noincremental']))
    for program,args in jobs:
        cmd=shutil.which(program,path=env.get('PATH'))
        if not cmd:continue
        try:
            subprocess.run([cmd,*args], env=env, timeout=20,
                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
        except (OSError,subprocess.TimeoutExpired):
            pass


def locked(operation):
    @wraps(operation)
    def serialized(*args, **kwargs):
        state = data_home() / '7zqt'
        reject_symlink(state)
        state.mkdir(parents=True, exist_ok=True)
        lock = state / '.lock'
        fd = os.open(lock, os.O_CREAT | os.O_RDWR | os.O_NOFOLLOW, 0o600)
        old_fd = None
        try:
            fcntl.flock(fd, fcntl.LOCK_EX)
            old_state = data_home() / '7zqt-plasma6'
            reject_symlink(old_state)
            if old_state.is_dir():
                old_fd = os.open(old_state / '.lock', os.O_CREAT | os.O_RDWR | os.O_NOFOLLOW, 0o600)
                fcntl.flock(old_fd, fcntl.LOCK_EX)
            return operation(*args, **kwargs)
        finally:
            if old_fd is not None:
                os.close(old_fd)
            os.close(fd)
    return serialized


@locked
def install(image: Path | None, binary: Path | None, flat: bool,
            force_submenu: bool = False, managers=None) -> list[Path]:
    if image is None and binary is None:
        raise ValueError('Bitte --appimage oder --binary angeben.')
    managers = tuple(('dolphin', 'nautilus', 'nemo') if managers is None else managers)
    home = data_home()
    state = home / '7zqt'
    check_owned_text(state/'integrations.json')
    legacy.preflight(home, reject_symlink, sha256)
    old_flat = home / '7zqt-plasma6/.flat-menu'
    carry_flat = old_flat.is_file() and not force_submenu
    if carry_flat:
        flat = True
    if not force_submenu and (state / '.flat-menu').is_file():
        flat = True
    # Check every managed destination before making any change.
    for candidate in (state / 'bridge.py', state / '.flat-menu', home / 'kio/servicemenus' / FILENAME_COMPRESS,
                      home / 'kio/servicemenus' / FILENAME_ARCHIVES,
                      home / 'applications' / FILENAME_APP):
        check_owned_text(candidate)
    for icon_name in ('7zqt', IDENT):
        check_owned_text(home / ('icons/hicolor/scalable/apps/' + icon_name + '.svg'),
                         '<!-- Managed by ' + IDENT + ' -->')
    check_owned_image(state / '7zqt.AppImage')
    extra = additional_files(home, state, MARKER,
        state / '7zqt.AppImage' if image is not None else None,
        binary.expanduser().absolute() if binary is not None else None,
        COMPRESSION + EXTRACT, ARCHIVE_MIMES, len(COMPRESSION), managers)
    for candidate, content, mode in extra:
        check_owned_text(candidate)
    command = ([str(state/'7zqt.AppImage'), '--appimage-extract-and-run', '--7zqt-action']
               if image is not None else ['/usr/bin/env','python3',str(state/'bridge.py'),'--binary',str(binary.expanduser().absolute())])
    shared = [shared_actions.prepare(name,state,MARKER,command,COMPRESSION+EXTRACT,
              len(COMPRESSION),reject_symlink) for name in ('thunar','cosmic') if name in managers]
    bridge = state / 'bridge.py'
    src = Path(__file__).resolve().parent / 'bridge.py'
    if not src.exists():
        raise ValueError('bridge.py fehlt neben install.py.')

    if image is not None:
        if not image.is_file():
            raise ValueError('AppImage nicht gefunden: ' + str(image))
        saved_image = state / '7zqt.AppImage'
        packaged_copy(image, saved_image)
        target_arg = '--appimage'
        executable = saved_image
    else:
        executable = binary.expanduser().absolute()
        if not executable.is_file() or not os.access(executable, os.X_OK):
            raise ValueError('7zqt ist nicht ausführbar: ' + str(executable))
        target_arg = '--binary'

    changes: list[Path] = []
    if carry_flat and atomic_text(state / '.flat-menu', MARKER + 'flat-menu\n', 0o600):
        changes.append(state / '.flat-menu')
    if force_submenu and (state / '.flat-menu').exists():
        (state / '.flat-menu').unlink()
    if atomic_text(bridge, MARKER + src.read_text(encoding='utf-8'), 0o755):
        changes.append(bridge)
    if image is not None:
        # Re-enter the stable AppImage so its bundled interpreter runs the bridge.
        bridge_exec = escape_desktop(str(executable)) + ' --appimage-extract-and-run --7zqt-action'
    else:
        bridge_exec = '/usr/bin/env python3 ' + escape_desktop(str(bridge)) + \
                      ' ' + target_arg + ' ' + escape_desktop(str(executable))
    menu_dir = home / 'kio' / 'servicemenus'
    menus = [
        (menu_dir / FILENAME_COMPRESS,
            desktop_menu('7-Zip', COMPRESSION, bridge_exec, flat,
                         'all/allfiles;inode/directory;')),
        (menu_dir / FILENAME_ARCHIVES,
            desktop_menu('7-Zip', EXTRACT, bridge_exec, flat,
                         ';'.join(ARCHIVE_MIMES) + ';')),
    ]
    for path, content in (menus if 'dolphin' in managers else []):
        if atomic_text(path, content, 0o755):
            changes.append(path)

    if image is not None:
        desktop = home / 'applications' / FILENAME_APP
        if atomic_text(desktop, desktop_app(executable), 0o644):
            changes.append(desktop)
        for icon_name in ('7zqt', IDENT):
            write_icon(home / 'icons/hicolor/scalable/apps' / (icon_name + '.svg'))

    for path, content, mode in extra:
        if atomic_text(path, content, mode):
            changes.append(path)
    for prepared in shared:
        shared_actions.commit(prepared,reject_symlink,atomic_text)
        if prepared[1] != prepared[2]: changes.append(prepared[0])
    if atomic_text(state/'integrations.json',MARKER+json.dumps(list(managers))+'\n',0o600):
        changes.append(state/'integrations.json')
    legacy.retire(home, image, reject_symlink, sha256)
    if changes:
        refresh_kde()
    return changes


@locked
def uninstall() -> list[Path]:
    home = data_home()
    state = home/'7zqt'
    shared = [shared_actions.prepare(name,state,MARKER,[],(),0,reject_symlink,remove=True)
              for name in ('thunar','cosmic') if (state/(name+'-actions.json')).exists()]
    check_owned_text(state/'integrations.json')
    files = [state/'integrations.json', home / 'kio' / 'servicemenus' / FILENAME_COMPRESS,
             home / 'kio' / 'servicemenus' / FILENAME_ARCHIVES,
             home / 'applications' / FILENAME_APP,
             home / '7zqt' / 'bridge.py',
             home / '7zqt' / '7zqt.AppImage',
             home / '7zqt' / '7zqt.sha256',
             home / '7zqt' / '.flat-menu']
    files.extend(additional_paths(home, COMPRESSION + EXTRACT))
    for candidate in additional_paths(home, COMPRESSION + EXTRACT):
        check_owned_text(candidate)
    # Refuse before deleting anything if any managed object was replaced.
    check_owned_image(home / '7zqt' / '7zqt.AppImage')
    for p in files:
        reject_symlink(p)
        if p.name == '.flat-menu':
            check_owned_text(p)
        if p.suffix == '.desktop' or p.name == 'bridge.py':
            check_owned_text(p)
    for icon_name in ('7zqt', IDENT):
        icon = home / 'icons/hicolor/scalable/apps' / (icon_name + '.svg')
        check_owned_text(icon, '<!-- Managed by ' + IDENT + ' -->')
    removed: list[Path] = []
    for prepared in shared:
        removed.append(shared_actions.commit(prepared,reject_symlink,atomic_text,remove=True))
    for p in files:
        if not p.exists():
            continue
        if p.suffix == '.desktop' or p.name == 'bridge.py':
            if not p.read_text(encoding='utf-8').startswith(MARKER):
                raise ValueError('Fremde Datei nicht entfernt: ' + str(p))
        p.unlink()
        removed.append(p)
    for icon_name in ('7zqt', IDENT):
        icon = home / 'icons/hicolor/scalable/apps' / (icon_name + '.svg')
        if icon.exists():
            icon.unlink()  # Ownership was checked before any files were removed.
            removed.append(icon)
    if removed:
        refresh_kde()
    return removed


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--install', action='store_true')
    mode.add_argument('--uninstall', action='store_true')
    mode.add_argument('--status', action='store_true')
    parser.add_argument('--appimage', type=Path)
    parser.add_argument('--binary', type=Path)
    parser.add_argument('--file-managers', default='auto',
                        help='auto, all, or comma-separated: '+','.join(MANAGERS))
    parser.add_argument('--flat-menu', action='store_true',
                        help='KIO 6.29 workaround: remove X-KDE-Submenu')
    parser.add_argument('--submenu', action='store_true',
                        help='Restore the original grouped submenu')
    args = parser.parse_args(argv)
    try:
        if args.status:
            home=data_home()
            print(json.dumps({
                'appimage': str(home/'7zqt/7zqt.AppImage'),
                'dolphin': (home/'kio/servicemenus'/FILENAME_COMPRESS).is_file(),
                'nautilus': (home/'nautilus-python/extensions/sevenzip_qt.py').is_file(),
                'caja': (home/'caja-python/extensions/sevenzip_qt.py').is_file(),
                'pcmanfm_actions': all((home/'file-manager/actions'/('7zqt-'+action[0]+'.desktop')).is_file() for action in COMPRESSION+EXTRACT),
                'thunar': (home/'7zqt/thunar-actions.json').is_file(),
                'cosmic': (home/'7zqt/cosmic-actions.json').is_file(),
                'detected': list(selected_managers('auto')),
                'nemo': all((home/'nemo/actions'/('7zqt-'+action[0]+'.nemo_action')).is_file() for action in COMPRESSION+EXTRACT),
            },ensure_ascii=False,indent=2))
            return 0
        if args.uninstall:
            changes = uninstall()
            print(f'7-Zip-Integration entfernt ({len(changes)} Dateien).')
        else:
            if args.binary and args.appimage:
                raise ValueError('Nur --binary oder --appimage möglich.')
            marker = data_home() / '7zqt' / '.flat-menu'
            if args.submenu and args.flat_menu:
                raise ValueError('--submenu und --flat-menu schließen sich aus')
            check_owned_text(marker)
            if args.submenu and marker.exists():
                marker.unlink()
            if args.flat_menu:
                marker.parent.mkdir(parents=True, exist_ok=True)
                atomic_text(marker, MARKER + 'flat-menu\n', 0o600)
            changes = install(args.appimage, args.binary, args.flat_menu, args.submenu, selected_managers(args.file_managers))
            print('7-Zip-Desktop-Integration bereit: ' + ', '.join(selected_managers(args.file_managers)))
            print('Betroffene Dateimanager bei Bedarf selbst neu starten, damit neue Aktionen geladen werden.')
            print('Modus: ' + ('flache Einträge' if marker.exists() else '7-Zip-Untermenü'))
            print('Neu installiert/aktualisiert: ' + str(len(changes)))
        return 0
    except (OSError, ValueError) as exc:
        print('7-Zip-Integration: ' + str(exc), file=sys.stderr)
        return 2


if __name__ == '__main__':
    sys.exit(main())
