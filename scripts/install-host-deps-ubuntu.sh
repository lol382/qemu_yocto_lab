#!/usr/bin/env bash
set -euo pipefail

# Official Yocto host packages (Ubuntu/Debian) + practical extras for
# QEMU Arm and U-Boot qemu_arm64 builds.
YOCTO_PACKAGES=(
  build-essential chrpath cpio debianutils diffstat file gawk gcc git
  iputils-ping libacl1 liblz4-tool locales python3 python3-git
  python3-jinja2 python3-pexpect python3-pip python3-subunit socat
  texinfo unzip wget xz-utils zstd
)

UBOOT_PACKAGES=(
  bc bison device-tree-compiler flex gcc-aarch64-linux-gnu
  libgnutls28-dev libncurses-dev libpython3-dev libssl-dev
  python3-pyelftools swig
)

QEMU_PACKAGES=(
  qemu-system qemu-utils
)

sudo apt-get update
sudo apt-get install -y "${YOCTO_PACKAGES[@]}" "${UBOOT_PACKAGES[@]}" "${QEMU_PACKAGES[@]}"

# Yocto expects a UTF-8 locale.
if ! locale -a | grep -qi '^en_US\.utf8$'; then
  sudo locale-gen en_US.UTF-8
fi

echo

echo "Host dependencies installed."
echo "Recommended next step: ./scripts/setup-poky-kirkstone.sh"
