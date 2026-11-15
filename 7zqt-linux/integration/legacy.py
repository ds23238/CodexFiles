"""Validate and retire only files owned by the former Plasma-specific layout."""
from pathlib import Path

IDENT = 'org.7zqt.plasma6'
MARKER = '# Managed by ' + IDENT + '. Do not edit this generated file.\n'
KEEP_MARKER = '# Managed by org.7zqt.linux. Do not edit this generated file.\n'


def owned_paths(home: Path) -> list[Path]:
    return [home / 'kio/servicemenus/7zqt-plasma6-compress.desktop',
            home / 'kio/servicemenus/7zqt-plasma6-archives.desktop',
            home / 'applications/7zqt-plasma6.desktop',
            home / '7zqt-plasma6/bridge.py', home / '7zqt-plasma6/.flat-menu',
            home / '7zqt-plasma6/7zqt.sha256', home / '7zqt-plasma6/7zqt.AppImage',
            home / 'icons/hicolor/scalable/apps/7zqt-plasma6.svg']


def preflight(home, reject_symlink, sha256):
    keep = home / '7zqt-plasma6/.keep-image'
    reject_symlink(keep)
    if keep.exists() and (not keep.is_file() or not keep.read_text().startswith(KEEP_MARKER)):
        raise ValueError('Foreign retention marker preserved: ' + str(keep))
    for path in owned_paths(home):
        reject_symlink(path)
        if not path.exists():
            continue
        if not path.is_file():
            raise ValueError('Legacy installation conflict: ' + str(path))
        if path.name == '7zqt.AppImage':
            receipt = path.with_suffix('.sha256')
            if not receipt.is_file() or receipt.read_text() != MARKER + sha256(path) + '\n':
                raise ValueError('Legacy AppImage changed; preserved: ' + str(path))
        else:
            marker = '<!-- Managed by '+IDENT+' -->' if path.suffix == '.svg' else MARKER
            if not path.read_text(encoding='utf-8').startswith(marker):
                raise ValueError('Foreign legacy file preserved: ' + str(path))


def retire(home, source, reject_symlink, sha256):
    preflight(home, reject_symlink, sha256)
    old_image = home / '7zqt-plasma6/7zqt.AppImage'
    keep_running = source is not None and old_image.exists() and source.samefile(old_image)
    keep = home / '7zqt-plasma6/.keep-image'
    if old_image.exists() and keep.is_file() and keep.read_text() == KEEP_MARKER + sha256(old_image) + '\n':
        keep_running = True
    for path in owned_paths(home):
        if keep_running and path in (old_image, old_image.with_suffix('.sha256')):
            continue
        if path.is_file():
            path.unlink()


def cleanup_source_receipt(home, source):
    if source == home / '7zqt-plasma6/7zqt.AppImage' and not source.exists():
        receipt = source.with_suffix('.sha256')
        if not receipt.is_symlink() and receipt.is_file() and receipt.read_text().startswith(MARKER):
            receipt.unlink()
        keep=source.parent/'.keep-image'
        if not keep.is_symlink() and keep.is_file() and keep.read_text().startswith(KEEP_MARKER):
            keep.unlink()


def remember_kept_source(home, source, atomic_text, sha256):
    old_image = home / '7zqt-plasma6/7zqt.AppImage'
    if old_image.exists() and source.samefile(old_image):
        atomic_text(old_image.parent / '.keep-image', KEEP_MARKER + sha256(source) + '\n', 0o600)
