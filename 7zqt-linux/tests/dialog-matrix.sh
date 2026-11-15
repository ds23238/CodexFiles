#!/usr/bin/env bash
set -euo pipefail
BUILD="$(cd "${1:?build}" && pwd -P)"
SOURCE="$(cd "${2:?source}" && pwd -P)"
OUT="$(realpath -m "${3:?evidence directory}")"
mkdir -p "$OUT"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
for language in en de; do
  for scale in 1 1.25 1.5 2; do
    for theme in light dark; do
      opts=()
      [[ "$theme" == dark ]] && opts+=(TEST_DARK=1)
      xvfb-run -a -s '-screen 0 2560x1600x24' env LANG=C.UTF-8 QT_QPA_PLATFORM=xcb \
        XDG_CONFIG_HOME="$PROFILE/config-$language-$scale-$theme" \
        TEST_LANGUAGE="$language" TEST_LANG_FILE="$SOURCE/Lang/de.txt" QT_SCALE_FACTOR="$scale" \
        TEST_SCREENSHOT="$OUT/dialog-$language-$scale-$theme.png" \
        TEST_EXTRACT_SCREENSHOT="$OUT/extract-$language-$scale-$theme.png" "${opts[@]}" \
        "$BUILD/CPP/7zip/UI/Qt/plasma6_dialog_test"
    done
  done
done
