#!/bin/sh
set -eu

MOD=lab_kmod
DEV=/dev/labkmod
SYS=/sys/class/misc/labkmod

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

pass() {
    echo "PASS: $1"
}

[ -d "/sys/module/${MOD}" ] || fail "module ${MOD} is not loaded"
[ -c "${DEV}" ] || fail "device ${DEV} is missing"
[ -r "${SYS}/counter" ] || fail "counter sysfs node is missing"
[ -r "${SYS}/last_cmd" ] || fail "last_cmd sysfs node is missing"

before="$(cat "${SYS}/counter")"
echo inc > "${DEV}"
after="$(cat "${SYS}/counter")"
expected=$((before + 1))
[ "${after}" -eq "${expected}" ] || fail "counter did not increment (${before} -> ${after})"

echo 42 > "${SYS}/counter"
[ "$(cat "${SYS}/counter")" = "42" ] || fail "sysfs write did not set counter to 42"

echo "set 7" > "${DEV}"
status="$(cat "${DEV}")"
echo "${status}" | grep -q "counter=7" || fail "device read did not report counter=7"
[ "$(cat "${SYS}/last_cmd")" = "set 7" ] || fail "last_cmd did not update"

pass "lab_kmod self-test completed"
