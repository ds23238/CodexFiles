#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SOURCE="${1:-$ROOT/work/source}"
BUILD="${2:-$ROOT/work/build}"
if [[ $# -gt 0 ]]; then shift; fi
if [[ $# -gt 0 ]]; then shift; fi
bash "$ROOT/scripts/bootstrap.sh" "$SOURCE"
options=(-DSEVENZIP_LINUX_RESOURCES="$ROOT" -DCMAKE_BUILD_TYPE=Release -DBUILD_QT_GUI=ON -DBUILD_TESTING="${BUILD_TESTING:-OFF}")
targets=(7zz 7zqt 7zqt_fm)
if [[ "${BUILD_TESTING:-OFF}" == ON ]]; then
  options+=(-DPLASMA6_TESTS="$ROOT/tests")
  targets+=(plasma6_dialog_test)
fi
cmake -S "$SOURCE" -B "$BUILD" -G Ninja "${options[@]}" "$@"
cmake --build "$BUILD" --target "${targets[@]}" -j "${JOBS:-4}"
