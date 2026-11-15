#!/usr/bin/env bash
# Tests the actual image with FUSE-free execution and an isolated user profile.
set -euo pipefail
IMAGE="$(realpath "${1:?actual AppImage}")"
PROFILE="$(mktemp -d)"
MOVED="$IMAGE.moved-for-smoke"
cleanup() {
  [[ ! -f "$MOVED" ]] || mv "$MOVED" "$IMAGE"
  rm -rf "$PROFILE"
}
trap cleanup EXIT
export HOME="$PROFILE" XDG_DATA_HOME="$PROFILE/data" XDG_CONFIG_HOME="$PROFILE/config" QT_QPA_PLATFORM=offscreen LANG=C.UTF-8
mkdir -p "$XDG_DATA_HOME/kio/servicemenus"
printf 'foreign menu preserved\n' > "$XDG_DATA_HOME/kio/servicemenus/user-keep.desktop"
"$IMAGE" --appimage-extract-and-run --selftest
SAVED="$XDG_DATA_HOME/7zqt-plasma6/7zqt.AppImage"
[[ -x "$SAVED" && -f "$XDG_DATA_HOME/kio/servicemenus/7zqt-plasma6-compress.desktop" ]]
python3 - <<'PY' > "$PROFILE/first.json"
import hashlib,json,os,pathlib
root=pathlib.Path(os.environ['XDG_DATA_HOME'])
print(json.dumps({str(p.relative_to(root)):[p.stat().st_mtime_ns,hashlib.sha256(p.read_bytes()).hexdigest()] for p in root.rglob('*') if p.is_file() and p.name!='.lock'},sort_keys=True))
PY
"$IMAGE" --appimage-extract-and-run --selftest
python3 - <<'PY' > "$PROFILE/second.json"
import hashlib,json,os,pathlib
root=pathlib.Path(os.environ['XDG_DATA_HOME'])
print(json.dumps({str(p.relative_to(root)):[p.stat().st_mtime_ns,hashlib.sha256(p.read_bytes()).hexdigest()] for p in root.rglob('*') if p.is_file() and p.name!='.lock'},sort_keys=True))
PY
cmp "$PROFILE/first.json" "$PROFILE/second.json"
echo 'PASS actual image first start, bundled Python installer and idempotent second start.'
mv "$IMAGE" "$MOVED"
printf 'actual image selection\n' > "$PROFILE/file ä.txt"
"$SAVED" --appimage-extract-and-run --7zqt-action add-zip "$PROFILE/file ä.txt"
"$SAVED" --appimage-extract-and-run --7zqt-exec 7zz t "$PROFILE/file ä.zip"
echo 'PASS stable image action after original download moved.'
"$SAVED" --appimage-extract-and-run --7zqt-uninstall
[[ ! -e "$SAVED" && ! -e "$XDG_DATA_HOME/kio/servicemenus/7zqt-plasma6-compress.desktop" ]]
[[ "$(cat "$XDG_DATA_HOME/kio/servicemenus/user-keep.desktop")" == 'foreign menu preserved' ]]
echo 'PASS actual image uninstall preserves foreign menu.'
