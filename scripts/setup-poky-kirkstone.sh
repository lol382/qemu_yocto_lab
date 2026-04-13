#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${1:-$HOME/fpt-yocto-lab}"
POKY_DIR="${WORKSPACE}/poky"
LAYER_SRC="${ROOT_DIR}/meta-fpt-lab"
LAYER_DST="${WORKSPACE}/meta-fpt-lab"
BUILD_DIR="build"
POKY_REF="${POKY_REF:-kirkstone}"

mkdir -p "${WORKSPACE}"

if [ ! -d "${POKY_DIR}/.git" ]; then
  git clone https://git.yoctoproject.org/poky "${POKY_DIR}"
fi

git -C "${POKY_DIR}" fetch --all --tags
git -C "${POKY_DIR}" checkout -B "fpt-${POKY_REF}" "origin/${POKY_REF}"

rm -rf "${LAYER_DST}"
cp -a "${LAYER_SRC}" "${LAYER_DST}"

cd "${POKY_DIR}"
# shellcheck disable=SC1091
source oe-init-build-env "${BUILD_DIR}" > /dev/null

python3 - <<'PY'
from pathlib import Path
p = Path('conf/local.conf')
text = p.read_text()
block = '''
# BEGIN FPT LAB
MACHINE = "qemuarm64"
BB_NUMBER_THREADS ?= "4"
PARALLEL_MAKE ?= "-j4"
# END FPT LAB
'''
if '# BEGIN FPT LAB' in text and '# END FPT LAB' in text:
    pre = text.split('# BEGIN FPT LAB')[0]
    post = text.split('# END FPT LAB', 1)[1]
    text = pre + block + post
else:
    text = text.rstrip() + '\n\n' + block
p.write_text(text)
PY

bitbake-layers add-layer "${LAYER_DST}" || true

echo
echo "Workspace ready: ${WORKSPACE}"
echo "Next: ${ROOT_DIR}/scripts/build-image.sh ${WORKSPACE}"
