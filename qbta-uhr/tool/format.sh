#!/bin/sh
# Formatiert bzw. prüft (--check) alle handgeschriebenen Dart-Dateien.
# Generierter Code (*.g.dart, l10n/gen) bleibt so, wie die Generatoren ihn erzeugen.
set -e
FILES=$(git ls-files '*.dart' | grep -v -E '\.g\.dart$|/l10n/gen/')
if [ "$1" = "--check" ]; then
  dart format --output=none --set-exit-if-changed $FILES
else
  dart format $FILES
fi
