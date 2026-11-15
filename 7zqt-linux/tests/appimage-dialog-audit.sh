#!/usr/bin/env bash
# Capture the actual packaged dialogs using their bundled translation catalogs.
set -euo pipefail
IMAGE="$(realpath "${1:?AppImage}")"
OUT="$(realpath -m "${2:?evidence directory}")"
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
for language in en de; do
  mkdir -p "$PROFILE/$language/7-Zip"
  choice=-
  [[ "$language" == de ]] && choice=de
  printf '[Options]\nLang=%s\n' "$choice" > "$PROFILE/$language/7-Zip/7-Zip.ini"
  env -u 7ZIP_LANG_DIR XDG_CONFIG_HOME="$PROFILE/$language" LANGUAGE=en_US LANG=C.UTF-8 QT_QPA_PLATFORM=xcb \
    xvfb-run -a -s '-screen 0 1920x1200x24' "$IMAGE" --appimage-extract-and-run \
    --7zqt-exec 7zqt_fm "--ui-audit=$OUT/$language"
done
python3 "$ROOT/tests/check-dialog-translations.py" "$OUT/en/manifest.json" "$OUT/de/manifest.json"
