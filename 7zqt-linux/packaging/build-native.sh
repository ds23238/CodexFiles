#!/usr/bin/env bash
# Build an unpackable system-Qt archive or Debian package; never publish it.
set -euo pipefail
umask 022
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
BUILD="$(cd "${1:?build directory}" && pwd -P)"
FORMAT="${2:?tar or deb}"
OUT="${3:-$ROOT/dist}"
VERSION="${VERSION:-26.06+linux1}"
[[ "$VERSION" =~ ^[0-9][A-Za-z0-9.+~]*$ ]] || { echo 'Invalid package version' >&2; exit 2; }
case "$FORMAT" in tar|deb) ;; *) echo 'Expected tar or deb' >&2; exit 2 ;; esac
case "$(LC_ALL=C readelf -h "$BUILD/7zz" | sed -n 's/.*Machine: *//p')" in
  AArch64) ARCH=arm64; GNU_TYPE=aarch64-linux-gnu ;;
  'Advanced Micro Devices X86-64') ARCH=amd64; GNU_TYPE=x86_64-linux-gnu ;;
  *) echo 'Unsupported binary architecture' >&2; exit 2 ;;
esac
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd -P)"
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/7zqt-package.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
DESTDIR="$STAGE" cmake --install "$BUILD" --prefix /usr
# Container/mounted-workspace umasks must not make system directories writable.
find "$STAGE" -type d -exec chmod 0755 {} +
chmod -R go-w "$STAGE"
[[ -x "$STAGE/usr/bin/7zqt-integrate" ]] || { echo 'Configure with scripts/build.sh to include Linux resources' >&2; exit 2; }
if [[ "$FORMAT" == tar ]]; then
  TARGET="$OUT/7zqt-linux-$VERSION-$ARCH.tar.xz"
  [[ ! -e "$TARGET" ]] || { echo 'Output already exists' >&2; exit 2; }
  cp "$ROOT/docs/PACKAGING.md" "$STAGE/README.md"
  tar -C "$STAGE" -cJf "$TARGET" .
else
  # Avoid conflicting with the official Debian 7zip package, which owns 7zz.
  mv "$STAGE/usr/bin/7zz" "$STAGE/usr/bin/7zqt-cli"
  mkdir -p "$STAGE/DEBIAN" "$STAGE/debian"
  cat > "$STAGE/debian/control" <<CONTROL
Source: sevenzip-qt
Section: utils
Priority: optional
Maintainer: 7-Zip Qt contributors <noreply@localhost>

Package: sevenzip-qt
Architecture: any
Description: 7-Zip archiver and two-panel Qt file manager
CONTROL
  # dpkg-shlibdeps consults the matching target distribution's installed shlibs
  # and symbol metadata. Cross packages must come from that same distribution.
  DEPS="$(cd "$STAGE" && DEB_HOST_ARCH="$ARCH" dpkg-shlibdeps -O \
    -l"/usr/lib/$GNU_TYPE" -eusr/bin/7zqt -eusr/bin/7zqt_fm -eusr/bin/7zqt-cli | sed -n 's/^shlibs:Depends=//p')"
  [[ -n "$DEPS" ]] || { echo 'Could not determine native dependencies' >&2; exit 2; }
  SIZE="$(du -sk "$STAGE/usr" | cut -f1)"
  cat > "$STAGE/DEBIAN/control" <<CONTROL
Package: sevenzip-qt
Version: $VERSION
Section: utils
Priority: optional
Architecture: $ARCH
Maintainer: 7-Zip Qt contributors <noreply@localhost>
Installed-Size: $SIZE
Depends: $DEPS, python3, qt6-qpa-plugins, qt6-translations-l10n
Recommends: qt6-wayland, xdg-utils
Suggests: python3-nautilus, python3-caja
Description: 7-Zip archiver and two-panel Qt file manager
 Archive management with the 7-Zip engine, Qt dialogs and optional per-user
 file-manager actions. Run 7zqt-integrate --install to enable detected adapters.
CONTROL
  chmod 0755 "$STAGE/DEBIAN"
  chmod 0644 "$STAGE/DEBIAN/control"
  rm -r "$STAGE/debian"
  TARGET="$OUT/sevenzip-qt_${VERSION}_${ARCH}.deb"
  [[ ! -e "$TARGET" ]] || { echo 'Output already exists' >&2; exit 2; }
  dpkg-deb --root-owner-group --build "$STAGE" "$TARGET"
fi
(cd "$OUT" && sha256sum "$(basename "$TARGET")" > "$(basename "$TARGET").sha256")
printf '%s\n' "$TARGET"
