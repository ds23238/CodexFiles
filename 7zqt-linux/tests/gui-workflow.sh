#!/usr/bin/env bash
# Drive actual 7zqt executables, not a fake progress worker.
set -euo pipefail
BUILD="$(cd "${1:?build}" && pwd -P)"
OUT="$(realpath -m "${2:?evidence}")"
mkdir -p "$OUT"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
export HOME="$PROFILE" XDG_CONFIG_HOME="$PROFILE/.config" LANG=C.UTF-8 QT_QPA_PLATFORM=xcb
export BUILD OUT PROFILE
head -c 25165824 /dev/urandom > "$PROFILE/input.bin"
xvfb-run -a -s '-screen 0 1600x1000x24' bash -euo pipefail <<'SESSION'
QT="$BUILD/CPP/7zip/UI/Qt/7zqt"
CAPTURE="$BUILD/CPP/7zip/UI/Qt/plasma6_dialog_test"
"$QT" a -t7z -mx9 "$PROFILE/actual.7z" "$PROFILE/input.bin" &
pid=$!
for attempt in {1..100}; do
  window="$(xdotool search --onlyvisible --name 'Compressing' 2>/dev/null | head -1 || true)"
  [[ -n "$window" ]] && break
  sleep .1
done
[[ -n "${window:-}" ]]
sleep .3
CAPTURE_DESKTOP="$OUT/actual-progress.png" "$CAPTURE"
wait "$pid"
"$BUILD/7zz" t "$PROFILE/actual.7z"
"$QT" x -ad "-o$PROFILE/unpacked" "$PROFILE/actual.7z" &
pid=$!
for attempt in {1..100}; do
  window="$(xdotool search --onlyvisible --name 'Extract' 2>/dev/null | head -1 || true)"
  [[ -n "$window" ]] && break
  sleep .1
done
[[ -n "${window:-}" ]]
xdotool windowfocus --sync "$window"
sleep .2
CAPTURE_DESKTOP="$OUT/actual-extract.png" "$CAPTURE"
xdotool key Return
wait "$pid"
cmp "$PROFILE/input.bin" "$PROFILE/unpacked/input.bin"
echo 'PASS native GUI compression/progress and extraction dialog roundtrip.'
SESSION
