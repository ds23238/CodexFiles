#!/usr/bin/env bash
# Materialize the exact audited Qt port + engine update; never reset a user's tree.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
DEST="${1:-$ROOT/work/source}"
PIN=9704bf4ac770f1491d24381afc09b801cd4ea4a8

(cd "$ROOT" && sha256sum -c patches/SHA256SUMS)
if [[ ! -e "$DEST" ]]; then
  mkdir -p "$(dirname "$DEST")"
  git clone https://github.com/MSteam/7zip-qt.git "$DEST"
  git -C "$DEST" checkout --detach "$PIN"
fi
[[ "$(git -C "$DEST" rev-parse HEAD)" == "$PIN" ]] || { echo 'Source HEAD differs from upstream.lock' >&2; exit 2; }
# Follow-up patches may change context of earlier patches. Compare against the
# complete series in a temporary index without modifying the user's real index.
INDEX="$(mktemp)"
rm "$INDEX"
trap 'rm -f "$INDEX"' EXIT
GIT_INDEX_FILE="$INDEX" git -C "$DEST" read-tree HEAD
for PATCH in "$ROOT"/patches/*.patch; do
  GIT_INDEX_FILE="$INDEX" git -C "$DEST" apply --cached --whitespace=nowarn "$PATCH"
done
if GIT_INDEX_FILE="$INDEX" git -c core.safecrlf=false -C "$DEST" diff --quiet; then
  echo 'Pinned patch series already present.'
  exit 0
fi
for PATCH in "$ROOT"/patches/*.patch; do
  if git -C "$DEST" apply --reverse --check "$PATCH" 2>/dev/null; then
    echo "Pinned patch already present: $(basename "$PATCH")"
  elif git -C "$DEST" apply --check "$PATCH" 2>/dev/null; then
    git -C "$DEST" apply "$PATCH"
  else
    echo "Patch conflicts with source edits: $PATCH; refusing to overwrite them." >&2
    exit 2
  fi
done
