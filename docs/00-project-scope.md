# FPT BSP Lab - Project Scope

## Goal
Build a portfolio-quality laptop-only lab that demonstrates the following skills:

1. Embedded Linux build flow with Yocto
2. QEMU-based bring-up without real hardware
3. U-Boot build and basic QEMU bootloader knowledge
4. Out-of-tree Linux kernel module development
5. Test-first validation and documentation habits

## Why this scope is realistic
Trying to fully reproduce a Renesas production boot chain on day one is too much.
This lab deliberately separates the work into two loops:

- Loop A: U-Boot + QEMU + generated DTB inspection
- Loop B: Yocto + QEMU + out-of-tree kernel module + self-test

That gives you a clean first deliverable fast, while still covering the vocabulary you need for interviews.

## MVP deliverables
- A custom Yocto image named `fpt-lab-image`
- A custom layer named `meta-fpt-lab`
- A loadable kernel module named `lab_kmod`
- A self-test script named `lab-selftest`
- A standalone U-Boot build for `qemu_arm64`
- A dumped QEMU DTB and DTS for explanation practice

## What you should be able to explain after finishing
- What BSP means in practice
- Why QEMU `virt` is useful for bring-up practice
- Difference between bootloader, kernel, root filesystem, and module
- Difference between a module parameter, a sysfs node, and a character device
- How an out-of-tree module is built in Yocto
- Why device tree exists and how QEMU can generate one
