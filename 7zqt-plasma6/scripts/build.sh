#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SOURCE="${1:-$ROOT/work/source}"
BUILD="${2:-$ROOT/work/build}"
bash "$ROOT/scripts/bootstrap.sh" "$SOURCE"
pkg-config --exists Qt6Widgets
cmake -S "$SOURCE" -B "$BUILD" -G Ninja -DCMAKE_BUILD_TYPE=Release -DPLASMA6_TESTS="$ROOT/tests"
cmake --build "$BUILD" --target 7zz 7zqt 7zqt_fm plasma6_dialog_test -j "${JOBS:-4}"
