#!/usr/bin/env bash
# Exercise the real installer dialog and saved-image handoff, never a fake GUI.
set -euo pipefail
IMAGE="$(realpath "${1:?AppImage}")"
PROBE="$(realpath "${2:?Qt desktop capture probe}")"
OUT="$(realpath -m "${3:?evidence directory}")"
mkdir -p "$OUT"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
export IMAGE PROBE OUT PROFILE
xvfb-run -a -s '-screen 0 1600x1000x24' bash -euo pipefail <<'GUI'
export LANG=C.UTF-8 LANGUAGE=de_DE QT_QPA_PLATFORM=xcb
for choice in cancel keep remove failure retain-on-error; do
  export HOME="$PROFILE/$choice" XDG_DATA_HOME="$PROFILE/$choice/data" XDG_CONFIG_HOME="$PROFILE/$choice/config"
  mkdir -p "$HOME/Downloads"
  download="$HOME/Downloads/7-Zip Test ä.AppImage"
  cp "$IMAGE" "$download"
  chmod +x "$download"
  if [[ "$choice" == failure ]]; then
    mkdir -p "$XDG_DATA_HOME/kio/servicemenus"
    printf 'foreign menu preserved\n' > "$XDG_DATA_HOME/kio/servicemenus/7zqt-plasma6-compress.desktop"
  fi
  if [[ "$choice" == retain-on-error ]]; then chmod 0555 "$HOME/Downloads"; fi
  "$download" --appimage-extract-and-run > "$OUT/$choice.log" 2>&1 &
  job=$!
  for attempt in {1..100}; do
    window="$(xdotool search --onlyvisible --name '^7-Zip installieren$' 2>/dev/null | head -1 || true)"
    [[ -n "$window" ]] && break
    sleep .1
  done
  [[ -n "${window:-}" ]]
  CAPTURE_DESKTOP="$OUT/installer-$choice-de.png" "$PROBE"
  xdotool windowfocus --sync "$window"
  case "$choice" in
    cancel) xdotool key Escape ;;
    keep) xdotool key Tab Return ;;
    remove|failure|retain-on-error) xdotool key Return ;;
  esac
  saved="$XDG_DATA_HOME/7zqt-plasma6/7zqt.AppImage"
  if [[ "$choice" == cancel ]]; then
    wait "$job"
    [[ -f "$download" && ! -e "$saved" && ! -e "$XDG_DATA_HOME/kio/servicemenus/7zqt-plasma6-compress.desktop" ]]
    echo 'PASS real installer cancellation preserves download and makes no installation.'
    continue
  fi
  if [[ "$choice" == failure || "$choice" == retain-on-error ]]; then
    title='^7-Zip-Installation fehlgeschlagen$'
    [[ "$choice" == retain-on-error ]] && title='^7-Zip$'
    for attempt in {1..100}; do
      notice="$(xdotool search --onlyvisible --name "$title" 2>/dev/null | head -1 || true)"
      [[ -n "$notice" ]] && break
      sleep .1
    done
    [[ -n "${notice:-}" && -f "$download" ]]
    CAPTURE_DESKTOP="$OUT/installer-$choice-notice-de.png" "$PROBE"
    xdotool windowfocus --sync "$notice"
    xdotool key Return
    if [[ "$choice" == failure ]]; then
      if wait "$job"; then exit 1; else [[ "$?" == 2 ]]; fi
      [[ "$(cat "$XDG_DATA_HOME/kio/servicemenus/7zqt-plasma6-compress.desktop")" == 'foreign menu preserved' ]]
      echo 'PASS real installation failure preserves download and foreign menu.'
      continue
    fi
    chmod 0755 "$HOME/Downloads"
  fi
  for attempt in {1..150}; do
    manager="$(xdotool search --onlyvisible --name '^7-Zip File Manager$' 2>/dev/null | head -1 || true)"
    [[ -n "$manager" ]] && break
    sleep .1
  done
  [[ -n "${manager:-}" && -x "$saved" ]]
  [[ "$(sha256sum "$saved" | cut -d' ' -f1)" == "$(sha256sum "$IMAGE" | cut -d' ' -f1)" ]]
  if [[ "$choice" == remove ]]; then [[ ! -e "$download" ]]; else [[ -f "$download" ]]; fi
  manager_pid="$(xdotool getwindowpid "$manager")"
  python3 - "$manager_pid" "$saved" <<'CHECK'
import pathlib,sys
values = pathlib.Path('/proc/'+sys.argv[1]+'/environ').read_bytes().split(b'\0')
assert b'APPIMAGE='+sys.argv[2].encode() in values, 'FM must run from managed AppImage'
CHECK
  CAPTURE_DESKTOP="$OUT/installed-$choice-de.png" "$PROBE"
  kill "$manager_pid"
  wait "$job" || true
  QT_QPA_PLATFORM=offscreen "$saved" --appimage-extract-and-run --selftest
  echo "PASS real installer $choice choice, verified saved image, managed FM process and subsequent direct start."
done
GUI
