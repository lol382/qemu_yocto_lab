SUMMARY = "Minimal QEMU image for the FPT BSP lab"
DESCRIPTION = "core-image-minimal extended with an out-of-tree kernel module and self-test script"

require recipes-core/images/core-image-minimal.bb

IMAGE_INSTALL:append = " kernel-module-lab-kmod lab-selftest kmod"
IMAGE_FEATURES += "allow-empty-password allow-root-login empty-root-password post-install-logging"
IMAGE_FSTYPES += " wic"
