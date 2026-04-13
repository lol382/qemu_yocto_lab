SUMMARY = "FPT QEMU/Yocto practice kernel module"
DESCRIPTION = "Simple out-of-tree kernel module exposing a misc device and sysfs nodes"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://COPYING.MIT;md5=19b5d9061141f7ab05cfcfdd4404ed08"

inherit module

SRC_URI = "file://Makefile \
           file://lab_kmod.c \
           file://COPYING.MIT"

S = "${WORKDIR}"

KERNEL_MODULE_AUTOLOAD += "lab_kmod"
