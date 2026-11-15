#!/usr/bin/env python3
"""Interactive relocation into the managed AppImage location."""
from __future__ import annotations

import os
from pathlib import Path
import stat
import subprocess
import sys

import install
import legacy
from desktops import installation_note, selected_managers


def remove_verified_download(source: Path, target: Path, original: os.stat_result) -> None:
    """Never delete a symlink or a download replaced during installation."""
    if source.samefile(target):
        raise ValueError("The running file is already the installed image.")
    current = source.lstat()
    if not stat.S_ISREG(current.st_mode) or (current.st_dev, current.st_ino,
            current.st_size, current.st_mtime_ns) != (original.st_dev, original.st_ino,
            original.st_size, original.st_mtime_ns):
        raise ValueError('The download changed and was kept.')
    install.check_owned_image(target)
    if install.sha256(source) != install.sha256(target):
        raise ValueError('The download differs and was kept.')
    source.unlink()


def clean_environment(appdir: Path) -> dict[str, str]:
    env = dict(os.environ)
    for key in list(env):
        if key.startswith('APPIMAGE') or key in ('APPDIR', 'ARGV0', 'OWD', 'PYTHONHOME',
                'PYTHONPATH', 'LD_LIBRARY_PATH', 'QT_PLUGIN_PATH', 'QT_QPA_PLATFORM_PLUGIN_PATH'):
            env.pop(key, None)
    for key, removed in [('PATH', str(appdir / 'usr/bin')), ('XDG_DATA_DIRS', str(appdir / 'usr/share'))]:
        if key in env:
            env[key] = ':'.join(p for p in env[key].split(':') if p != removed)
    return env


def main() -> int:
    source = Path(os.environ['APPIMAGE']).absolute()
    appdir = Path(os.environ['APPDIR'])
    target = install.data_home() / '7zqt/7zqt.AppImage'
    args = sys.argv[1:]
    if source == target or (target.exists() and source.samefile(target)):
        install.install(source, None, False, managers=selected_managers('auto'))
        os.execv(str(appdir / 'usr/bin/7zqt_fm'), ['7zqt_fm', *args])
    original = source.lstat()
    tool = str(appdir / 'usr/bin/7zqt')
    # --selftest remains scriptable and retains its input image.
    choice = 10 if args == ['--selftest'] else subprocess.run(
        [tool, '--7zqt-install-prompt', str(target), installation_note()], check=False).returncode
    if choice not in (0, 10):
        return 0 if choice == 20 else 2
    try:
        install.install(source, None, False, managers=selected_managers('auto'))
        install.check_owned_image(target)
        if install.sha256(source) != install.sha256(target):
            raise ValueError('Installed copy verification failed.')
    except (OSError, ValueError) as exc:
        subprocess.run([tool, '--7zqt-install-error', str(exc)], check=False)
        return 2
    if choice == 10:
        legacy.remember_kept_source(install.data_home(), source, install.atomic_text, install.sha256)
    if choice == 0:
        try:
            remove_verified_download(source, target, original)
            legacy.cleanup_source_receipt(install.data_home(), source)
        except (OSError, ValueError) as exc:
            # Installation succeeded. Explain why the download had to be retained,
            # then start the verified managed copy anyway.
            subprocess.run([tool, '--7zqt-install-warning', str(exc)], check=False)
    # Re-enter the saved image; AppRun now sees its expected location and directly
    # starts FM. Preserve arguments without shell expansion and support no-FUSE hosts.
    os.execve(str(target), [str(target), '--appimage-extract-and-run', *args], clean_environment(appdir))
    return 2


if __name__ == '__main__':
    sys.exit(main())
