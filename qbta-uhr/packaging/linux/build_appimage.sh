#!/bin/sh
# Erzeugt ein AppImage aus dem Linux-Release-Build.
#
# Aufruf (nach `flutter build linux --release`):
#   packaging/linux/build_appimage.sh <version> [arch]
# Benötigt: patchelf, appimagetool (Pfad über $APPIMAGETOOL, Standard: im PATH).
#
# Mitgeliefert werden Bibliotheken, die nicht auf jedem Desktop installiert
# sind (Tray: Ayatana AppIndicator samt Abhängigkeiten, Benachrichtigungen:
# libnotify). GTK, GStreamer und glibc kommen vom System – so passen Themes,
# Schriften und Audio zur jeweiligen Distribution. Gebaut wird auf einer
# älteren LTS-Basis (Ubuntu 22.04), damit das AppImage auch auf älteren
# Systemen läuft.
set -eu
VERSION="$1"
ARCH="${2:-x86_64}"
FLUTTER_ARCH=$([ "$ARCH" = "aarch64" ] && echo arm64 || echo x64)
BUNDLE="build/linux/$FLUTTER_ARCH/release/bundle"
APPDIR="build/appimage/QBTA_Uhr.AppDir"
OUT="build/appimage/QBTA_Uhr-$VERSION-$ARCH.AppImage"
APPIMAGETOOL="${APPIMAGETOOL:-appimagetool}"

[ -x "$BUNDLE/qbta_uhr" ] || { echo "Kein Linux-Build unter $BUNDLE" >&2; exit 1; }

rm -rf "$APPDIR" "$OUT"
mkdir -p "$APPDIR/usr/lib/qbta-uhr" "$APPDIR/usr/share/metainfo" "$APPDIR/usr/share/applications" \
  "$APPDIR/usr/share/icons/hicolor/256x256/apps" "$APPDIR/usr/share/icons/hicolor/scalable/apps"
cp -a "$BUNDLE/." "$APPDIR/usr/lib/qbta-uhr/"
LIBDIR="$APPDIR/usr/lib/qbta-uhr/lib"

# Abhängigkeiten auflösen und mitliefern.
EXTRA="libayatana-appindicator3.so.1 libayatana-indicator3.so.7 libayatana-ido3-0.4.so.0 \
libdbusmenu-glib.so.4 libdbusmenu-gtk3.so.4 libnotify.so.4"
for lib in $EXTRA; do
  path=$(ldconfig -p | awk -v l="$lib" '$1 == l && /x86-64|AArch64/ { print $NF; exit }')
  [ -n "$path" ] || { echo "Bibliothek $lib nicht gefunden (Build-Abhängigkeit installieren)" >&2; exit 1; }
  cp -L "$path" "$LIBDIR/$lib"
done

# Alle Bibliotheken im Bundle suchen ihre Abhängigkeiten zuerst neben sich
# (statt in Build-Pfaden des CI-Rechners).
for so in "$LIBDIR"/*.so*; do
  patchelf --set-rpath '$ORIGIN' "$so"
done

# Desktop-Integration
cp packaging/linux/de.qbta.Uhr.desktop "$APPDIR/de.qbta.Uhr.desktop"
cp packaging/linux/de.qbta.Uhr.desktop "$APPDIR/usr/share/applications/"
cp packaging/linux/de.qbta.Uhr.png "$APPDIR/de.qbta.Uhr.png"
cp packaging/linux/de.qbta.Uhr.png "$APPDIR/.DirIcon"
cp packaging/linux/de.qbta.Uhr.png "$APPDIR/usr/share/icons/hicolor/256x256/apps/"
cp packaging/linux/de.qbta.Uhr.svg "$APPDIR/usr/share/icons/hicolor/scalable/apps/"
cp packaging/linux/de.qbta.Uhr.metainfo.xml "$APPDIR/usr/share/metainfo/de.qbta.Uhr.appdata.xml"

cat > "$APPDIR/AppRun" <<'APPRUN'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/lib/qbta-uhr/qbta_uhr" "$@"
APPRUN
chmod +x "$APPDIR/AppRun"

ARCH="$ARCH" "$APPIMAGETOOL" --appimage-extract-and-run --no-appstream "$APPDIR" "$OUT"
echo "$OUT"
