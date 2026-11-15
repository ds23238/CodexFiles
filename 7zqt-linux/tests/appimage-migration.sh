#!/usr/bin/env bash
# Upgrade a real preceding image, preserving foreign entries and its menu choice.
set -euo pipefail
OLD="$(realpath "${1:?previous AppImage}")"
IMAGE="$(realpath "${2:?new AppImage}")"
PROBE="$(realpath "${3:?Qt capture probe}")"
OUT="$(realpath -m "${4:?evidence directory}")"
mkdir -p "$OUT"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
export HOME="$PROFILE/home" XDG_DATA_HOME="$PROFILE/data" XDG_CONFIG_HOME="$PROFILE/config"
export LANG=C.UTF-8 LANGUAGE=de_DE XDG_CURRENT_DESKTOP=GNOME QT_QPA_PLATFORM=offscreen
"$OLD" --appimage-extract-and-run --7zqt-install-flat
[[ -f "$XDG_DATA_HOME/7zqt-plasma6/7zqt.AppImage" ]]
printf 'foreign dolphin menu\n' > "$XDG_DATA_HOME/kio/servicemenus/user-keep.desktop"
mkdir -p "$XDG_DATA_HOME/nemo/actions"
printf 'foreign nemo action\n' > "$XDG_DATA_HOME/nemo/actions/user-keep.nemo_action"
download="$PROFILE/New 7-Zip ' 100%.AppImage"
cp "$IMAGE" "$download"
chmod +x "$download"
export OLD IMAGE PROBE OUT PROFILE download
xvfb-run -a -s '-screen 0 1600x1000x24' bash -euo pipefail <<'GUI'
export QT_QPA_PLATFORM=xcb
"$download" --appimage-extract-and-run > "$OUT/migration-process.log" 2>&1 &
job=$!
for i in {1..100}; do
  window="$(xdotool search --onlyvisible --name '^7-Zip installieren$' 2>/dev/null | head -1 || true)"
  [[ -n "$window" ]] && break
  sleep .1
done
[[ -n "${window:-}" ]]
CAPTURE_DESKTOP="$OUT/migration-installer-de.png" "$PROBE"
xdotool windowfocus --sync "$window"
xdotool key Return
for i in {1..150}; do
  manager="$(xdotool search --onlyvisible --name '^7-Zip Qt$' 2>/dev/null | head -1 || true)"
  [[ -n "$manager" ]] && break
  sleep .1
done
[[ -n "${manager:-}" ]]
saved="$XDG_DATA_HOME/7zqt/7zqt.AppImage"
[[ -f "$saved" && ! -e "$download" ]]
[[ ! -e "$XDG_DATA_HOME/7zqt-plasma6/7zqt.AppImage" && ! -e "$XDG_DATA_HOME/7zqt-plasma6/7zqt.sha256" ]]
[[ ! -e "$XDG_DATA_HOME/kio/servicemenus/7zqt-plasma6-compress.desktop" && ! -e "$XDG_DATA_HOME/applications/7zqt-plasma6.desktop" ]]
[[ -f "$XDG_DATA_HOME/applications/org.7zqt.linux.desktop" && -f "$XDG_DATA_HOME/nautilus-python/extensions/sevenzip_qt.py" ]]
[[ -f "$XDG_DATA_HOME/nemo/actions/7zqt-add-zip.nemo_action" && -f "$XDG_DATA_HOME/7zqt/.flat-menu" ]]
python3 - "$XDG_DATA_HOME/kio/servicemenus/7zqt-compress.desktop" <<'FLAT'
from pathlib import Path
import sys
assert 'X-KDE-Submenu' not in Path(sys.argv[1]).read_text()
FLAT
manager_pid="$(xdotool getwindowpid "$manager")"
python3 - "$manager_pid" "$saved" <<'CHECK'
from pathlib import Path
import sys
assert b'APPIMAGE='+sys.argv[2].encode() in Path('/proc/'+sys.argv[1]+'/environ').read_bytes().split(b'\0')
CHECK
CAPTURE_DESKTOP="$OUT/migration-managed-fm-de.png" "$PROBE"
kill "$manager_pid"
wait "$job" || true
GUI
"$XDG_DATA_HOME/7zqt/7zqt.AppImage" --appimage-extract-and-run --7zqt-uninstall
[[ "$(cat "$XDG_DATA_HOME/kio/servicemenus/user-keep.desktop")" == 'foreign dolphin menu' ]]
[[ "$(cat "$XDG_DATA_HOME/nemo/actions/user-keep.nemo_action")" == 'foreign nemo action' ]]
echo 'PASS actual UI3 -> UI4 migration, single managed image, old download removal, new file-manager adapters, retained flat menu and foreign entries.'
