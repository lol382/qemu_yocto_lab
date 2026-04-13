#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${1:-$HOME/fpt-yocto-lab}"
POKY_DIR="${WORKSPACE}/poky"
BUILD_DIR="build"
IMAGE="${IMAGE:-fpt-lab-image}"

cd "${POKY_DIR}"
# shellcheck disable=SC1091
source oe-init-build-env "${BUILD_DIR}" > /dev/null
bitbake "${IMAGE}"

echo
echo "Build complete. Image artifacts are under:"
echo "  ${POKY_DIR}/${BUILD_DIR}/tmp/deploy/images/qemuarm64/"
