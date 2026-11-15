#!/usr/bin/env bash
# Packaging candidate only. Publishing requires separate actual image acceptance.
set -euo pipefail
umask 022
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_BUILD=0
if [[ "${1:-}" == --test-build ]]; then
  TEST_BUILD=1
  shift
  echo 'EXPERIMENTAL TEST BUILD: explicitly requested; full desktop acceptance is incomplete.'
else
  python3 "$ROOT/scripts/release-gate.py"
fi
SOURCE="$(cd "${1:?source directory}" && pwd -P)"
BUILD="$(cd "${2:?tested build directory}" && pwd -P)"
OUT="${3:-$ROOT/dist}"
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64) EXPECTED_MACHINE='Advanced Micro Devices X86-64' ;;
  aarch64) EXPECTED_MACHINE=AArch64 ;;
  *) echo "Unsupported native AppImage architecture: $ARCH" >&2; exit 2 ;;
esac
ACTUAL_MACHINE="$(LC_ALL=C readelf -h "$BUILD/7zz" | sed -n 's/.*Machine: *//p')"
[[ "$ACTUAL_MACHINE" == "$EXPECTED_MACHINE" ]] || {
  echo 'AppImage bundling must run with target-architecture Qt/Python; cross binaries alone are insufficient.' >&2
  exit 2
}
export ARCH
TOOLS="$ROOT/work/tools/$ARCH"
python3 "$ROOT/scripts/fetch-tools.py" "$TOOLS"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd -P)"
APPDIR="$(mktemp -d "$OUT/AppDir.XXXXXX")"
# Only this newly-created directory is cleaned up on failure.
trap 'rm -rf "$APPDIR"' EXIT
BIN="$BUILD/CPP/7zip/UI/Qt"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/7zqt" "$APPDIR/usr/share/applications" "$APPDIR/usr/lib"
cp "$BIN/7zqt" "$BIN/7zqt_fm" "$BUILD/7zz" "$APPDIR/usr/bin/"
cp -a "$SOURCE/Lang" "$APPDIR/usr/bin/Lang"
# Qt's own controls/file dialogs need their catalog as well as 7-Zip's Lang file.
QT_TRANSLATIONS="$("${QMAKE:-qmake6}" -query QT_INSTALL_TRANSLATIONS)"
[[ -f "$QT_TRANSLATIONS/qtbase_de.qm" ]]
mkdir -p "$APPDIR/usr/share/qt/translations"
cp "$QT_TRANSLATIONS/qtbase_de.qm" "$APPDIR/usr/share/qt/translations/"
cp "$ROOT"/integration/*.{py,svg} "$APPDIR/usr/share/7zqt/"
cp "$ROOT/packaging/org.7zqt.linux.desktop" "$APPDIR/usr/share/applications/"
cp "$ROOT/packaging/AppRun" "$APPDIR/AppRun"
chmod +x "$APPDIR/AppRun"
# Ship a complete interpreter/stdlib instead of assuming Python on the target.
PYTHON="$(command -v python3)"
STDLIB="$(python3 -c 'import sysconfig;print(sysconfig.get_path("stdlib"))')"
cp -L "$PYTHON" "$APPDIR/usr/bin/python3"
cp -a "$STDLIB" "$APPDIR/usr/lib/"
if [[ -d "$STDLIB/../python3/dist-packages" ]]; then
  : # Distribution packages are not required by the standard-library-only bridge.
fi
cp -a "$ROOT/LICENSES" "$APPDIR/usr/share/7zqt/"
export APPIMAGE_EXTRACT_AND_RUN=1
# Qt plugin is an AppImage too; a wrapper allows linuxdeploy to locate it.
WRAP="$(mktemp -d "$OUT/tools.XXXXXX")"
trap 'rm -rf "$APPDIR" "$WRAP"' EXIT
printf '#!/bin/sh\nexec "%s" "$@"\n' "$TOOLS/linuxdeploy-plugin-qt.AppImage" > "$WRAP/linuxdeploy-plugin-qt"
chmod +x "$WRAP/linuxdeploy-plugin-qt"
export PATH="$WRAP:$PATH"
export EXTRA_PLATFORM_PLUGINS='libqwayland-egl.so;libqwayland-generic.so;libqoffscreen.so'
# Wayland platforms dynamically load shell/decoration/graphics integrations;
# these are not visible in the platform plugin's ELF dependency list.
QT_PLUGINS="$("${QMAKE:-qmake6}" -query QT_INSTALL_PLUGINS)"
for category in wayland-shell-integration wayland-decoration-client wayland-graphics-integration-client; do
  [[ -d "$QT_PLUGINS/$category" ]]
  mkdir -p "$APPDIR/usr/plugins/$category"
  cp -a "$QT_PLUGINS/$category/." "$APPDIR/usr/plugins/$category/"
done
libs=()
while IFS= read -r -d '' lib; do libs+=(--library "$lib"); done < <(find "$APPDIR/usr/lib" "$APPDIR/usr/plugins" -name '*.so' -type f -print0)
cp "$ROOT/packaging/7zqt.png" "$WRAP/org.7zqt.linux.png"
"$TOOLS/linuxdeploy.AppImage" --appdir "$APPDIR" \
  --executable "$APPDIR/usr/bin/7zqt" --executable "$APPDIR/usr/bin/7zqt_fm" \
  --executable "$APPDIR/usr/bin/7zz" --executable "$APPDIR/usr/bin/python3" \
  --desktop-file "$ROOT/packaging/org.7zqt.linux.desktop" --icon-file "$WRAP/org.7zqt.linux.png" \
  "${libs[@]}" --plugin qt
# Match the Wayland app ID / desktop basename, including theme lookup in Plasma.
mkdir -p "$APPDIR/usr/share/icons/hicolor/128x128/apps"
cp "$ROOT/packaging/7zqt.png" "$APPDIR/usr/share/icons/hicolor/128x128/apps/org.7zqt.linux.png"
cp "$ROOT/packaging/7zqt.png" "$APPDIR/org.7zqt.linux.png"
cp "$ROOT/packaging/AppRun" "$APPDIR/AppRun"
cp "$ROOT/packaging/7zqt.png" "$APPDIR/.DirIcon"
# Include redistribution notices and a precise build-package inventory.
mkdir -p "$APPDIR/usr/share/7zqt/third-party-licenses"
for copyright in /usr/share/doc/*/copyright; do
  [[ -f "$copyright" ]] || continue
  package="${copyright%/copyright}"; package="${package##*/}"
  cp -L "$copyright" "$APPDIR/usr/share/7zqt/third-party-licenses/$package.txt"
done
cp -a /usr/share/common-licenses "$APPDIR/usr/share/7zqt/"
dpkg-query -W -f='${binary:Package}\t${Version}\t${source:Package}\t${source:Version}\n' > "$APPDIR/usr/share/7zqt/build-packages.tsv"
cp "$ROOT/upstream.lock" "$ROOT/LICENSE_NOTICES.md" "$APPDIR/usr/share/7zqt/"
if [[ "$TEST_BUILD" == 1 ]]; then
  printf 'EXPERIMENTAL TEST BUILD, not a production release. Full desktop acceptance remains incomplete.\n' > "$APPDIR/usr/share/7zqt/TEST_BUILD_NOTICE.txt"
fi
for platform in libqxcb.so libqwayland-generic.so; do
  [[ -n "$(find "$APPDIR" -name "$platform" -print -quit)" ]]
done
APPDIR="$APPDIR" QT_QPA_PLATFORM=offscreen "$APPDIR/AppRun" --7zqt-exec 7zqt_fm --selftest
# Explicitly verify that the copied Python runs without host PythonHOME/paths.
PYTHONHOME="$APPDIR/usr" LD_LIBRARY_PATH="$APPDIR/usr/lib:$APPDIR/usr/lib/$(gcc -dumpmachine)" \
  "$APPDIR/usr/bin/python3" -I -c 'import argparse,fcntl,hashlib,json,pathlib,subprocess,urllib.parse'
SUFFIX=
[[ "$TEST_BUILD" == 1 ]] && SUFFIX=-experimental-test
OUTPUT="$OUT/7zqt-linux-26.06${SUFFIX}-${ARCH}.AppImage"
[[ ! -e "$OUTPUT" ]] || { echo 'Refusing to overwrite an existing artifact.' >&2; exit 2; }
chmod -R a+rX "$APPDIR"
chmod -R go-w "$APPDIR"
"$TOOLS/appimagetool.AppImage" --runtime-file "$TOOLS/runtime.AppImage" "$APPDIR" "$OUTPUT"
file "$OUTPUT"
(cd "$OUT" && sha256sum "$(basename "$OUTPUT")" > "$(basename "$OUTPUT").sha256")
echo 'CANDIDATE ONLY: first-start, relocation, uninstall, X11/Wayland and clean target-desktop distro tests required before publishing.'
