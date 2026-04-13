SUMMARY = "Self-test script for the FPT lab kernel module"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://COPYING.MIT;md5=19b5d9061141f7ab05cfcfdd4404ed08"

SRC_URI = "file://lab-selftest.sh \
           file://COPYING.MIT"

S = "${WORKDIR}"

inherit allarch

do_install() {
    install -d ${D}${bindir}
    install -m 0755 ${WORKDIR}/lab-selftest.sh ${D}${bindir}/lab-selftest
}
