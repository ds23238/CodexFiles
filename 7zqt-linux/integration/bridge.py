#!/usr/bin/env python3
"""Dolphin → unmodified 7zqt parser bridge (no shell, no dangerous -y).

Use python3 bridge.py --binary /path/to/7zqt <action> FILE... for a source build.
Use python3 bridge.py --appimage /path/to/file.AppImage <action> FILE... for a packaged build.
"""
from __future__ import annotations

import argparse
import os
from pathlib import Path
import subprocess
import sys
import urllib.parse

ACTIONS = (
    'add-dialog', 'add-7z', 'add-zip', 'open-archive', 'extract-dialog',
    'extract-here', 'extract-folder', 'test',
    'hash-crc32', 'hash-sha256', 'hash-sha1', 'hash-blake2sp',
)
ARCHIVE_ENDINGS = (
    '.tar.zst', '.tar.gz', '.tar.xz', '.tar.bz2', '.tar.lzma', '.tar.lz4',
    '.tgz', '.tbz2', '.txz', '.tzst', '.7z', '.zip', '.rar', '.tar',
    '.gz', '.bz2', '.xz', '.zst', '.lzma', '.wim', '.iso', '.cab', '.arj',
    '.cpio', '.rpm', '.deb', '.chm', '.dmg', '.xar', '.lzh',
)


def paths_from_dolphin(raw: list[str]) -> list[Path]:
    """Validate local files only. %F is preferred over %U; handle file:// too."""
    paths: list[Path] = []
    for argument in raw:
        if argument.startswith('file://'):
            url = urllib.parse.urlparse(argument)
            if url.netloc not in ('', 'localhost'):
                raise ValueError('Remote URLs sind nicht unterstützt: ' + argument)
            if url.query or url.fragment:
                raise ValueError('Datei-URL mit Query/Fragment nicht unterstützt.')
            argument = urllib.parse.unquote(url.path, errors='strict')
        elif '://' in argument:
            raise ValueError('Nur lokale Dateien: ' + argument)
        if '\x00' in argument:
            raise ValueError('Ungültiger Null-Byte-Pfad.')
        path = Path(os.path.abspath(argument))
        if not path.exists():
            raise ValueError('Datei oder Ordner nicht gefunden: ' + str(path))
        if not (path.is_file() or path.is_dir()):
            raise ValueError('Kein regulärer Datei- oder Ordnerpfad: ' + str(path))
        if path not in paths:
            paths.append(path)
    if not paths:
        raise ValueError('Keine Datei gewählt.')
    return paths


def safe_base(name: str) -> str:
    return 'Archiv' if name in ('', '.', '..') else name


def archive_base(path: Path) -> str:
    base = path.name
    if path.is_dir():
        return base
    for suffix in ARCHIVE_ENDINGS:
        if base.lower().endswith(suffix) and len(base) > len(suffix):
            return safe_base(base[:-len(suffix)])
    return safe_base(path.stem or base)


def common_parent(paths: list[Path]) -> Path:
    shared = Path(os.path.commonpath([str(x.parent) for x in paths]))
    # Never attempt to create an archive in / for selections spanning roots.
    if shared == Path('/'):
        return paths[0].parent
    return shared


def available_name(parent: Path, basename: str, suffix: str) -> Path:
    """Never silently update an existing archive from a quick-add command."""
    for n in range(10000):
        name = f'{basename}{suffix}' if n == 0 else f'{basename} ({n}){suffix}'
        candidate = parent / name
        if not os.path.lexists(candidate):
            return candidate
    raise ValueError('Kein freier Dateiname für das Archiv.')


def add_command(action: str, paths: list[Path]) -> tuple[Path, list[str]]:
    folder = common_parent(paths)
    single = len(paths) == 1
    base = (archive_base(paths[0]) if single else folder.name) or 'Archiv'
    archive_type = '.zip' if action == 'add-zip' else '.7z'
    destination = available_name(folder, base, archive_type)
    # -ad means interactive settings. Force format only for quick actions.
    command = ['a']
    if action == 'add-dialog':
        command.append('-ad')
    elif action == 'add-zip':
        command.append('-tzip')
    else:
        command.append('-t7z')
    command.extend([str(destination), '-spd'])
    # Only use relative names when all selected items are siblings: this makes
    # archive entries match the original Explorer context-menu behavior.
    # Relative paths preserve the selected subtree without disclosing /home/user
    # or the absolute build/runtime directory in stored archive member names.
    real_common = Path(os.path.commonpath([str(p.parent) for p in paths]))
    if real_common == Path('/') and any(p.parent != folder for p in paths):
        raise ValueError('Auswahl über getrennte Wurzelordner: bitte einen gemeinsamen Unterordner wählen.')
    for path in paths:
        relative = os.path.relpath(path, folder)
        command.append('./' + relative if relative.startswith(('-', '@')) else relative)
    return folder, command


def extraction_commands(action: str, paths: list[Path]) -> list[tuple[Path, list[str]]]:
    all_commands: list[tuple[Path, list[str]]] = []
    for path in paths:
        if path.is_dir():
            raise ValueError('Bitte ein Archiv statt eines Ordners wählen: ' + str(path))
        cmd = ['x']
        if action == 'extract-dialog':
            cmd.append('-ad')
        if action == 'extract-here':
            cmd.append('-o' + str(path.parent))
        elif action == 'extract-folder':
            # Keep extracting into one predictable folder, not an automatically
            # renamed one; the original 7-Zip handles existing folders as well.
            cmd.append('-o' + str(path.parent / archive_base(path)))
        cmd.append(str(path))
        all_commands.append((path.parent, cmd))
    return all_commands


def commands_for(action: str, paths: list[Path]) -> list[tuple[Path, list[str]]]:
    if action not in ACTIONS:
        raise ValueError('Unbekannte Aktion: ' + action)
    if action.startswith('add-'):
        return [add_command(action, paths)]
    if action == 'open-archive':
        return [(p.parent, [str(p)]) for p in paths if p.is_file()]
    if action.startswith('extract-'):
        return extraction_commands(action, paths)
    if action == 'test':
        if any(p.is_dir() for p in paths):
            raise ValueError('Zum Prüfen bitte Archivdateien auswählen.')
        return [(p.parent, ['t', str(p)]) for p in paths]
    method = action.removeprefix('hash-').upper()
    return [(common_parent(paths), ['h', '-scrc' + method, '-spd', *[str(p) for p in paths]])]


def report_error(message: str) -> None:
    print('7-Zip: ' + message, file=sys.stderr)
    # Never pass the error text to a shell. kdialog is optional on non-KDE hosts.
    if os.environ.get('DISPLAY') or os.environ.get('WAYLAND_DISPLAY'):
        try:
            subprocess.run(['kdialog', '--title', '7-Zip', '--error', message],
                           timeout=12, check=False, stdout=subprocess.DEVNULL,
                           stderr=subprocess.DEVNULL)
        except (FileNotFoundError, subprocess.TimeoutExpired):
            pass


def run_action(binary: list[str], action: str, paths: list[Path]) -> int:
    for cwd, args in commands_for(action, paths):
        command = [*binary, *args]
        # No shell; Unicode, newline, apostrophe, backslash and spaces remain
        # separate literal argv elements. The worker shows progress or prompts.
        try:
            outcome = subprocess.run(command, cwd=str(cwd), check=False)
        except OSError as exc:
            raise ValueError('7zqt konnte nicht gestartet werden: ' + str(exc)) from exc
        if outcome.returncode != 0:
            # 7-Zip exit code 255 denotes cancellation. Do not call it an error.
            if outcome.returncode != 255:
                report_error(f'Aktion „{action}“ beendet mit Code {outcome.returncode}.')
            return outcome.returncode
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    target = parser.add_mutually_exclusive_group(required=True)
    target.add_argument('--binary', help='Full path to a compiled 7zqt executable')
    target.add_argument('--appimage', help='Full path to an AppImage containing 7zqt')
    parser.add_argument('action', choices=ACTIONS)
    parser.add_argument('files', nargs='+')
    args = parser.parse_args(argv)
    try:
        paths = paths_from_dolphin(args.files)
        if args.binary:
            exe = Path(args.binary).expanduser().absolute()
            if not exe.is_file() or not os.access(exe, os.X_OK):
                raise ValueError('7zqt ist nicht ausführbar: ' + str(exe))
            if args.action == 'open-archive':
                exe = exe.with_name('7zqt_fm')
                if not exe.is_file() or not os.access(exe, os.X_OK):
                    raise ValueError('7zqt_fm ist nicht ausführbar: ' + str(exe))
            command = [str(exe)]
        else:
            exe = Path(args.appimage).expanduser().absolute()
            if not exe.is_file() or not os.access(exe, os.X_OK):
                raise ValueError('AppImage ist nicht ausführbar: ' + str(exe))
            command = [str(exe), '--7zqt-exec', '7zqt_fm' if args.action == 'open-archive' else '7zqt']
        return run_action(command, args.action, paths)
    except (ValueError, OSError) as exc:
        report_error(str(exc))
        return 2


if __name__ == '__main__':
    sys.exit(main())
