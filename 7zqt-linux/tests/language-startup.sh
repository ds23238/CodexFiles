#!/usr/bin/env bash
set -euo pipefail
BUILD="$(realpath "${1:?build}")"
SOURCE="$(realpath "${2:?source}")"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT
export BUILD SOURCE PROFILE
xvfb-run -a bash -euo pipefail <<'GUI'
export QT_QPA_PLATFORM=xcb LANG=C.UTF-8
Q="$BUILD/CPP/7zip/UI/Qt"
for variant in auto-de forced-en forced-de; do
  export XDG_CONFIG_HOME="$PROFILE/$variant" LANGUAGE=de_DE TEST_EXPECT_GERMAN=1
  mkdir -p "$XDG_CONFIG_HOME/7-Zip"
  case "$variant" in
    forced-en) printf '[Options]\nLang=-\n' > "$XDG_CONFIG_HOME/7-Zip/7-Zip.ini"; export TEST_EXPECT_GERMAN=0 ;;
    forced-de) printf '[Options]\nLang=de\n' > "$XDG_CONFIG_HOME/7-Zip/7-Zip.ini"; export LANGUAGE=en_US ;;
  esac
  env 7ZIP_LANG_DIR="$SOURCE/Lang" TEST_AUTO_LANGUAGE=1 "$Q/plasma6_dialog_test"
  dump="$(env 7ZIP_LANG_DIR="$SOURCE/Lang" "$Q/7zqt_fm" --lang-dump)"
  printf '%s\n' "$dump"
  if [[ "$TEST_EXPECT_GERMAN" == 1 ]]; then
    [[ "$dump" == *'BTN_CANCEL=Abbrechen'* && "$dump" == *'LANG_LOADED=1'* ]]
  else
    [[ "$dump" == *'BTN_CANCEL=Cancel'* && "$dump" == *'LANG_LOADED=0'* ]]
  fi
  echo "PASS language precedence $variant"
done
GUI
