#!/bin/sh
# Erzeugt ein .deb aus dem Linux-Release-Build.
# Aufruf: packaging/deb/build_deb.sh <version> [arch]   (nach flutter build linux --release)
set -e
VERSION="$1"
ARCH="${2:-amd64}"
FLUTTER_ARCH=$([ "$ARCH" = "arm64" ] && echo arm64 || echo x64)
ROOT="build/deb/qbta-uhr_${VERSION}_${ARCH}"
rm -rf "$ROOT"
mkdir -p "$ROOT/DEBIAN" "$ROOT/opt/qbta-uhr" "$ROOT/usr/bin" "$ROOT/usr/share/applications" \
  "$ROOT/usr/share/metainfo" "$ROOT/usr/share/icons/hicolor/scalable/apps" "$ROOT/usr/share/icons/hicolor/256x256/apps"
cp -r "build/linux/$FLUTTER_ARCH/release/bundle/." "$ROOT/opt/qbta-uhr/"
ln -s /opt/qbta-uhr/qbta_uhr "$ROOT/usr/bin/qbta_uhr"
cp packaging/linux/de.qbta.Uhr.desktop "$ROOT/usr/share/applications/"
cp packaging/linux/de.qbta.Uhr.metainfo.xml "$ROOT/usr/share/metainfo/"
cp packaging/linux/de.qbta.Uhr.svg "$ROOT/usr/share/icons/hicolor/scalable/apps/"
cp packaging/linux/de.qbta.Uhr.png "$ROOT/usr/share/icons/hicolor/256x256/apps/"
cat > "$ROOT/DEBIAN/control" <<CONTROL
Package: qbta-uhr
Version: $VERSION
Architecture: $ARCH
Maintainer: QBTA Uhr <noreply@qbta.de>
Depends: libgtk-3-0, libayatana-appindicator3-1, libnotify4, gstreamer1.0-plugins-good
Section: utils
Priority: optional
Description: Datenschutzfreundliche Uhr: Wecker, Weltuhr, Timer, Stoppuhr
 Material-3-Uhr ohne Netzwerkzugriff, ohne Tracking.
CONTROL
dpkg-deb --build --root-owner-group "$ROOT"
echo "$ROOT.deb"
