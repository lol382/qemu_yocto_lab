# FPT BSP Lab - Test Plan

## Test objective
Confirm that the image boots in QEMU and that `lab_kmod` is built, autoloaded, and usable from both `/dev` and `/sys`.

## Entry criteria
- `bitbake fpt-lab-image` succeeds
- `runqemu qemuarm64 nographic` reaches a shell prompt

## Manual smoke test
Inside the guest:

```sh
uname -a
lsmod | grep lab_kmod
ls -l /dev/labkmod
cat /sys/class/misc/labkmod/counter
cat /sys/class/misc/labkmod/last_cmd
cat /dev/labkmod
echo inc > /dev/labkmod
cat /sys/class/misc/labkmod/counter
echo 42 > /sys/class/misc/labkmod/counter
cat /dev/labkmod
lab-selftest
```

## Expected result
- `lab_kmod` appears in `lsmod`
- `/dev/labkmod` exists
- sysfs nodes exist
- counter changes on both device writes and sysfs writes
- `lab-selftest` prints `PASS`

## Negative test ideas
- `echo abc > /sys/class/misc/labkmod/counter` should fail
- `rmmod lab_kmod` should remove `/dev/labkmod`
- `modprobe lab_kmod counter=9 greeting=test` should change initial state
