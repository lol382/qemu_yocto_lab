#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${1:-$HOME/fpt-yocto-lab}"
UBOOT_DIR="${WORKSPACE}/u-boot"
ENVSTORE="${UBOOT_DIR}/envstore.img"

if [ ! -f "${UBOOT_DIR}/u-boot.bin" ]; then
  echo "u-boot.bin not found. Run build-uboot.sh first." >&2
  exit 1
fi

if [ ! -f "${ENVSTORE}" ]; then
  qemu-img create -f raw "${ENVSTORE}" 64M >/dev/null
fi

qemu-system-aarch64 \
  -machine virt \
  -nographic \
  -cpu cortex-a57 \
  -bios "${UBOOT_DIR}/u-boot.bin" \
  -drive if=pflash,format=raw,index=1,file="${ENVSTORE}"
