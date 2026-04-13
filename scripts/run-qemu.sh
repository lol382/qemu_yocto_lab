#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${1:-$HOME/fpt-yocto-lab}"
POKY_DIR="${WORKSPACE}/poky"
BUILD_DIR="build"

cd "${POKY_DIR}"
# shellcheck disable=SC1091
source oe-init-build-env "${BUILD_DIR}" > /dev/null

# nographic keeps everything in the terminal.
runqemu qemuarm64 nographic
