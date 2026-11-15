#!/usr/bin/env bash
# Materialize the exact audited Qt port + engine update; never reset a user's tree.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
DEST="${1:-$ROOT/work/source}"
PIN=9704bf4ac770f1491d24381afc09b801cd4ea4a8
PATCH="$ROOT/patches/0001-plasma6-engine2606.patch"
(cd "$ROOT" && sha256sum -c patches/SHA256SUMS)
if [[ ! -e "$DEST" ]]; then
  mkdir -p "$(dirname "$DEST")"
  git clone https://github.com/MSteam/7zip-qt.git "$DEST"
  git -C "$DEST" checkout --detach "$PIN"
fi
[[ "$(git -C "$DEST" rev-parse HEAD)" == "$PIN" ]] || { echo 'Source HEAD differs from upstream.lock' >&2; exit 2; }
if git -C "$DEST" apply --reverse --check "$PATCH" 2>/dev/null; then
  echo 'Pinned patch already present.'
elif [[ -z "$(git -C "$DEST" status --porcelain)" ]]; then
  git -C "$DEST" apply --check "$PATCH"
  git -C "$DEST" apply "$PATCH"
else
  echo 'Source has unrelated edits; refusing to overwrite them.' >&2
  exit 2
fi
