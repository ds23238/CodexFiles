#!/bin/sh
# Datenschutz-Prüfungen für CI (docs/PLAN.md, Abschnitt 3).
#   tool/check_privacy.sh apk <pfad.apk>    – APK darf INTERNET nicht anfordern
#   tool/check_privacy.sh deps              – keine Netzwerk-/Tracking-Pakete als direkte Abhängigkeit
set -e
case "$1" in
  apk)
    AAPT=$(ls "$ANDROID_HOME"/build-tools/*/aapt2 | tail -1)
    PERMS=$("$AAPT" dump permissions "$2")
    echo "$PERMS"
    if echo "$PERMS" | grep -E "android.permission.(INTERNET|ACCESS_NETWORK_STATE|READ_EXTERNAL_STORAGE|ACCESS_FINE_LOCATION|ACCESS_COARSE_LOCATION)"; then
      echo "FEHLER: unerlaubte Berechtigung im APK" >&2
      exit 1
    fi
    ;;
  deps)
    if grep -E "^\s+(http|dio|firebase_[a-z_]+|sentry[a-z_]*|google_fonts|google_mobile_ads|url_launcher|package_info_plus|device_info_plus):" pubspec.yaml; then
      echo "FEHLER: unerlaubte direkte Abhängigkeit (siehe docs/DEPENDENCIES.md)" >&2
      exit 1
    fi
    ;;
  *)
    echo "Aufruf: $0 apk <apk> | deps" >&2
    exit 2
    ;;
esac
echo "Datenschutz-Prüfung bestanden"
