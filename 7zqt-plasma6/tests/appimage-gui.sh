#!/usr/bin/env bash
set -euo pipefail
IMAGE="$(realpath "${1:?AppImage}")"
PROBE="$(realpath "${2:?native Qt screenshot probe}")"
OUT="$(realpath -m "${3:?evidence directory}")"
mkdir -p "$OUT"
export IMAGE PROBE OUT
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
export HOME="$PROFILE" XDG_CONFIG_HOME="$PROFILE/config" LANG=C.UTF-8 QT_QPA_PLATFORM=xcb
xvfb-run -a -s '-screen 0 1600x1000x24' bash -euo pipefail <<'GUI'
"$IMAGE" --appimage-extract-and-run --7zqt-exec 7zqt_fm > "$OUT/filemanager.log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
for attempt in {1..80}; do
  window="$(xdotool search --onlyvisible --name '7-Zip File Manager' 2>/dev/null | head -1 || true)"
  [[ -n "$window" ]] && break
  sleep .2
done
[[ -n "${window:-}" ]]
xdotool windowsize "$window" 1200 800
sleep .5
CAPTURE_DESKTOP="$OUT/appimage-x11.png" "$PROBE"
echo 'PASS actual AppImage File Manager window exposed on X11.'
GUI
mkdir -m700 "$PROFILE/runtime"
export XDG_RUNTIME_DIR="$PROFILE/runtime"
renderer=(--use-pixman)
help="$(weston --help 2>&1)"
[[ "$help" == *--renderer* ]] && renderer=(--renderer=pixman)
weston --backend=headless "${renderer[@]}" --socket=image-wayland --idle-time=0 --log="$OUT/weston.log" &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; rm -rf "$PROFILE"' EXIT
for attempt in {1..80}; do [[ -S "$XDG_RUNTIME_DIR/image-wayland" ]] && break; sleep .1; done
QT_QPA_PLATFORM=wayland WAYLAND_DISPLAY=image-wayland "$IMAGE" --appimage-extract-and-run --7zqt-exec 7zqt_fm "--screenshot=$OUT/appimage-wayland.png"
[[ -s "$OUT/appimage-wayland.png" ]]
echo 'PASS actual AppImage File Manager window rendered with bundled Wayland plugin.'
