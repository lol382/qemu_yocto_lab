#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${1:-$HOME/fpt-yocto-lab}"
UBOOT_DIR="${WORKSPACE}/u-boot"
OUT_DIR="${WORKSPACE}/artifacts/dtb"
mkdir -p "${OUT_DIR}"

if [ ! -f "${UBOOT_DIR}/u-boot.bin" ]; then
  echo "u-boot.bin not found. Run build-uboot.sh first." >&2
  exit 1
fi

# QEMU writes the DTB early, so a short timeout is enough.
timeout 2s qemu-system-aarch64 \
  -machine virt,gic-version=3,dumpdtb="${OUT_DIR}/qemu.dtb" \
  -cpu cortex-a57 \
  -m 1024 \
  -nographic \
  -bios "${UBOOT_DIR}/u-boot.bin" >/dev/null 2>&1 || true

dtc -I dtb -O dts -o "${OUT_DIR}/qemu.dts" "${OUT_DIR}/qemu.dtb"

echo "Generated:"
echo "  ${OUT_DIR}/qemu.dtb"
echo "  ${OUT_DIR}/qemu.dts"
