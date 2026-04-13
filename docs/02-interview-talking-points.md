# Interview Talking Points

## One-minute summary
I built a laptop-only embedded Linux lab using Yocto, QEMU, U-Boot, and an out-of-tree kernel module. I used Yocto to generate a minimal `qemuarm64` image, added my own layer with a kernel module recipe, and validated the image inside QEMU using a self-test script. Separately, I built U-Boot for the QEMU `virt` platform and dumped the generated device tree so I could explain the boot flow and hardware description path.

## Low-level vocabulary this lab supports
- BSP: bootloader + kernel + drivers + platform configuration
- Device tree: runtime hardware description used by the OS
- Out-of-tree module: driver/module source built outside the main kernel tree
- sysfs: kernel-to-userspace attribute export mechanism
- misc device: lightweight character device registration path
- QEMU `virt`: generic virtual platform used for bring-up and emulation

## Honest but strong positioning
I did not claim production silicon bring-up ownership. Instead, I can show that I understand the development flow, build tooling, boot stages, module integration path, and how to test and document the result in a structured way.
