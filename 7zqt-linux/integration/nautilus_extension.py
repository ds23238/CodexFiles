# Installed by the 7-Zip Qt installer; no Qt/Python ABI injected into Nautilus.
from __future__ import annotations

import configparser
import json
import os
from pathlib import Path

import gi
try:
    gi.require_version('Nautilus', '4.1')
except ValueError:
    gi.require_version('Nautilus', '4.0')
from gi.repository import GObject, Nautilus, Gio, GLib


def german_ui() -> bool:
    config = Path(os.environ.get('XDG_CONFIG_HOME') or Path.home() / '.config') / '7-Zip/7-Zip.ini'
    settings = configparser.ConfigParser(interpolation=None)
    try:
        settings.read(config, encoding='utf-8')
        selected = settings.get('Options', 'Lang', fallback='').strip()
    except (OSError, configparser.Error):
        selected = ''
    if selected == '-':
        return False
    if selected:
        return Path(selected).stem.lower() == 'de'
    for name in GLib.get_language_names():
        language = name.split('_')[0].split('-')[0]
        if language not in ('C', 'POSIX'):
            return language == 'de'
    return False


class SevenZipQtMenuProvider(GObject.GObject, Nautilus.MenuProvider):
    def get_file_items(self, *args):
        files = args[-1] if args else []
        if not files:
            return []
        paths = []
        for entry in files:
            path = Gio.File.new_for_uri(entry.get_uri()).get_path()
            if path is None:
                return []
            paths.append(path)
        state = Path(os.environ.get('XDG_DATA_HOME') or Path.home() / '.local/share') / '7zqt'
        try:
            config = json.loads((state / 'desktop.json').read_text(encoding='utf-8').split('\n', 1)[1])
        except (OSError, ValueError, IndexError):
            return []
        if not isinstance(config, dict) or not isinstance(config.get('command'), list) or not config['command']:
            return []
        if not all(isinstance(arg, str) for arg in config['command']):
            return []
        if not isinstance(config.get('actions'), list) or not isinstance(config.get('archive_mimes'), list):
            return []
        if not all(isinstance(row, list) and len(row)==5 and all(isinstance(v,str) for v in row[:4]) and isinstance(row[4],bool) for row in config['actions']):
            return []
        german = german_ui()
        archive = all(not entry.is_directory() and entry.get_mime_type() in config['archive_mimes'] for entry in files)
        menu = Nautilus.Menu()
        for action, de, en, icon, archive_only in config['actions']:
            if archive_only and not archive:
                continue
            item = Nautilus.MenuItem(name='org.7zqt.linux::'+action, label=de if german else en)
            # No icon/tip/priority properties: unsupported/deprecated in current Nautilus.
            item.connect('activate', self._activate, config['command'], action, paths)
            menu.append_item(item)
        root = Nautilus.MenuItem(name='org.7zqt.linux', label='7-Zip')
        root.set_submenu(menu)
        return [root]

    @staticmethod
    def _activate(item, command, action, paths):
        # Argument vector only. Never join selected names into a shell command.
        process = Gio.Subprocess.new([*command, action, *paths], Gio.SubprocessFlags.NONE)
        process.wait_async(None, lambda child, result: child.wait_finish(result))
