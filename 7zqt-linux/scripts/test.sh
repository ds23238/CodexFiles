#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
BUILD="$(cd "${1:-$ROOT/work/build}" && pwd -P)"
export SEVENZIP_BUILD="$BUILD"
python3 -m unittest discover -s "$ROOT/tests" -v
for script in "$ROOT/packaging/AppRun" "$ROOT/packaging/build-appimage.sh" "$ROOT"/scripts/*.sh "$ROOT"/tests/*.sh; do
  bash -n "$script"
done
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
XDG_CONFIG_HOME="$PROFILE" QT_QPA_PLATFORM=offscreen "$BUILD/CPP/7zip/UI/Qt/7zqt_fm" --selftest
xvfb-run -a -s '-screen 0 2560x1600x24' env XDG_CONFIG_HOME="$PROFILE" QT_QPA_PLATFORM=xcb \
  TEST_SCREENSHOT="${SCREENSHOT:-$PROFILE/dialog.png}" "$BUILD/CPP/7zip/UI/Qt/plasma6_dialog_test"
