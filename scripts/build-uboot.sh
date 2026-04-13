#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${1:-$HOME/fpt-yocto-lab}"
UBOOT_DIR="${WORKSPACE}/u-boot"
UBOOT_REF="${UBOOT_REF:-master}"

mkdir -p "${WORKSPACE}"

if [ ! -d "${UBOOT_DIR}/.git" ]; then
  git clone https://source.denx.de/u-boot/u-boot.git "${UBOOT_DIR}"
fi

git -C "${UBOOT_DIR}" fetch --all --tags
git -C "${UBOOT_DIR}" checkout "${UBOOT_REF}"
make -C "${UBOOT_DIR}" distclean
make -C "${UBOOT_DIR}" CROSS_COMPILE=aarch64-linux-gnu- qemu_arm64_defconfig
make -C "${UBOOT_DIR}" CROSS_COMPILE=aarch64-linux-gnu- -j"$(nproc)"

echo
echo "Built U-Boot at: ${UBOOT_DIR}/u-boot.bin"
