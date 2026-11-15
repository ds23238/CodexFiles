#!/usr/bin/env bash
set -euo pipefail
BUILD="$(realpath "${1:?build}")"
SOURCE="$(realpath "${2:?source}")"
OUT="$(realpath -m "${3:?evidence directory}")"
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
for language in en de; do
  mkdir -p "$PROFILE/$language/7-Zip"
  choice=-
  [[ "$language" == de ]] && choice=de
  printf '[Options]\nLang=%s\n' "$choice" > "$PROFILE/$language/7-Zip/7-Zip.ini"
  env XDG_CONFIG_HOME="$PROFILE/$language" LANGUAGE=en_US LANG=C.UTF-8 QT_QPA_PLATFORM=xcb \
    7ZIP_LANG_DIR="$SOURCE/Lang" xvfb-run -a -s '-screen 0 1920x1200x24' \
    "$BUILD/CPP/7zip/UI/Qt/7zqt_fm" "--ui-audit=$OUT/$language"
done
python3 "$ROOT/tests/check-dialog-translations.py" "$OUT/en/manifest.json" "$OUT/de/manifest.json"
