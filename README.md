# FPT QEMU + Yocto + U-Boot + Kernel Module Lab

This repository is a laptop-only practice project intended to help you talk about:

- QEMU-based bring-up
- Yocto image builds
- U-Boot on the QEMU `virt` platform
- out-of-tree kernel modules
- sysfs and character devices
- test planning and documentation

It is designed to be the **first deliverable** you can realistically finish without a Renesas evaluation board.

---

## 1. What this project builds

### Loop A: U-Boot learning loop
- Build upstream U-Boot for `qemu_arm64`
- Run it on QEMU `virt`
- Dump the QEMU-generated DTB and convert it to DTS

### Loop B: Yocto learning loop
- Build a custom image `fpt-lab-image`
- Add a custom layer `meta-fpt-lab`
- Build and autoload `lab_kmod`
- Run `lab-selftest` inside QEMU

---

## 2. Repository layout

```text
fpt_qemu_yocto_lab/
├── README.md
├── docs/
├── scripts/
└── meta-fpt-lab/
    ├── conf/
    ├── recipes-core/
    └── recipes-kernel/
```

---

## 3. Recommended host

Ubuntu 22.04 or 24.04.
If you are on Windows, use WSL2.

---

## 4. Quick start

### 4.1 Install host packages

```sh
./scripts/install-host-deps-ubuntu.sh
```

### 4.2 Set up Poky (Kirkstone)

```sh
./scripts/setup-poky-kirkstone.sh
```

Default workspace:

```text
$HOME/fpt-yocto-lab
```

### 4.3 Build the Yocto image

```sh
./scripts/build-image.sh
```

### 4.4 Boot the image in QEMU

```sh
./scripts/run-qemu.sh
```

Inside the guest, run:

```sh
lab-selftest
```

### 4.5 Build U-Boot separately

```sh
./scripts/build-uboot.sh
./scripts/run-uboot.sh
```

### 4.6 Dump the QEMU-generated device tree

```sh
./scripts/dump-qemu-dtb.sh
```

---

## 5. Module behavior

The kernel module creates:

- `/dev/labkmod`
- `/sys/class/misc/labkmod/counter`
- `/sys/class/misc/labkmod/last_cmd`

It also exports module parameters under:

- `/sys/module/lab_kmod/parameters/counter`
- `/sys/module/lab_kmod/parameters/greeting`

### Device commands

```sh
echo inc > /dev/labkmod
echo "inc 5" > /dev/labkmod
echo "set 12" > /dev/labkmod
echo reset > /dev/labkmod
cat /dev/labkmod
```

### Sysfs commands

```sh
cat /sys/class/misc/labkmod/counter
echo 42 > /sys/class/misc/labkmod/counter
cat /sys/class/misc/labkmod/last_cmd
```

---

## 6. Manual validation checklist

Inside QEMU:

```sh
uname -a
lsmod | grep lab_kmod
ls -l /dev/labkmod
cat /sys/class/misc/labkmod/counter
cat /dev/labkmod
lab-selftest
```

Expected result:

- image boots
- module is loaded automatically
- device exists
- sysfs nodes exist
- self-test prints `PASS`

---

## 7. Suggested evidence for your interview portfolio

Capture these files after your first successful run:

- `bootlog.txt`
- `uboot-log.txt`
- `qemu.dtb`
- `qemu.dts`
- screenshot of QEMU guest running `lab-selftest`
- short design note explaining the boot flow

---

## 8. Suggested talking points

- Why use `qemuarm64` first instead of a real board?
- What is the boundary between U-Boot, kernel, rootfs, and module?
- How does an out-of-tree kernel module get built in Yocto?
- What does device tree solve?
- What is the difference between sysfs and `/dev`?

---

## 9. Optional next steps

1. Add a kernel config fragment in a `.bbappend`
2. Add a DT overlay or device-tree parsing example
3. Boot the Yocto image through U-Boot rather than `runqemu`
4. Add CI with a smoke-test log parser
5. Add a second module that consumes a DT property
