#!/usr/bin/env bash
# A real Dolphin process and a real service-menu selection on virtual X11.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
BUILD="$(cd "${1:?build directory}" && pwd -P)"
OUT="${2:?evidence directory}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd -P)"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
export HOME="$PROFILE" XDG_DATA_HOME="$PROFILE/.local/share" XDG_CONFIG_HOME="$PROFILE/.config"
if [[ "${SPECIAL_PATHS:-}" == 1 ]]; then
  XDG_DATA_HOME="$PROFILE/"'data %percent "quote" $cash `tick` \slash'
  export XDG_DATA_HOME
fi
export XDG_RUNTIME_DIR="$PROFILE/runtime" QT_QPA_PLATFORM=xcb LANG=C.UTF-8
mkdir -m700 -p "$XDG_RUNTIME_DIR"
mkdir "$PROFILE/selection"
printf 'Dolphin end-to-end\n' > "$PROFILE/selection/file ä.txt"
python3 "$ROOT/integration/install.py" --install --binary "$BUILD/CPP/7zip/UI/Qt/7zqt"
# Type=Service is KDE-specific. desktop-file-validate understands Application,
# Link and Directory; record its diagnostic rather than silently ignoring it.
for menu in "$XDG_DATA_HOME"/kio/servicemenus/*.desktop; do
  desktop-file-validate "$menu" || true
done
export BUILD OUT PROFILE
xvfb-run -a -s '-screen 0 1600x1000x24' dbus-run-session bash -euo pipefail <<'SESSION'
dolphin --new-window --select "$PROFILE/selection/file ä.txt" > "$OUT/dolphin.log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for attempt in {1..60}; do
  window="$(xdotool search --onlyvisible --class dolphin 2>/dev/null | head -1 || true)"
  [[ -n "$window" ]] && break
  sleep .2
done
[[ -n "${window:-}" ]]
xdotool windowsize "$window" 1100 800
xdotool windowfocus --sync "$window"
sleep 1
# F2 focuses the selected item's editor; Escape cancels before any rename.
xdotool key --clearmodifiers F2
sleep .2
xdotool key Escape
xdotool key --clearmodifiers shift+F10
sleep .5
xdotool key 7 Right
sleep 1
CAPTURE_DESKTOP="$OUT/dolphin-context.png" "$BUILD/CPP/7zip/UI/Qt/plasma6_dialog_test"
# Keep the context open for a screen capture; menu action is exercised separately.
xdotool key Home Down Return
for attempt in {1..80}; do
  [[ -f "$PROFILE/selection/file ä.zip" ]] && break
  sleep .2
done
[[ -f "$PROFILE/selection/file ä.zip" ]]
"$BUILD/7zz" t "$PROFILE/selection/file ä.zip"
echo 'PASS Dolphin context-menu ZIP action produced valid archive.'
SESSION
