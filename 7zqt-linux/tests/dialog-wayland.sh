#!/usr/bin/env bash
# Weston is used only as a nested headless Wayland test compositor, not Plasma.
set -euo pipefail
BUILD="$(cd "${1:?build}" && pwd -P)"
OUT="$(realpath -m "${2:?evidence}")"
mkdir -p "$OUT"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
mkdir -m700 "$PROFILE/runtime"
export XDG_RUNTIME_DIR="$PROFILE/runtime" HOME="$PROFILE" LANG=C.UTF-8
renderer=(--use-pixman)
help="$(weston --help 2>&1)"
[[ "$help" == *--renderer* ]] && renderer=(--renderer=pixman)
weston --backend=headless "${renderer[@]}" --width=1920 --height=1080 --socket=7zqt-wayland \
  --idle-time=0 --log="$OUT/weston.log" &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; rm -rf "$PROFILE"' EXIT
for attempt in {1..60}; do
  [[ -S "$XDG_RUNTIME_DIR/7zqt-wayland" ]] && break
  sleep .2
done
[[ -S "$XDG_RUNTIME_DIR/7zqt-wayland" ]]
QT_QPA_PLATFORM=wayland WAYLAND_DISPLAY=7zqt-wayland TEST_SCREENSHOT="$OUT/dialog-wayland.png" \
  "$BUILD/CPP/7zip/UI/Qt/plasma6_dialog_test"
