KBRANCH ?= "main"

require recipes-kernel/starry/starry-yocto.inc

SRC_URI = "gitsm://github.com/kylin-x-kernel/StarryOS.git;branch=main;protocol=https"

# Use git for applying any patches to avoid quilt-native dependency
PATCHTOOL = "git"

# Do not pull default cross binutils/gcc deps; kernel.bbclass handles deps explicitly
INHIBIT_DEFAULT_DEPS = "1"

LICENSE = "Apache-2.0 & MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=175792518e4ac015ab6696d16c4f607e \
                    file://arceos/LICENSE;md5=175792518e4ac015ab6696d16c4f607e \
                    file://local_crates/arm-gic/LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"
STARRY_VERSION ?= "0.1.0"
SRCREV = "${AUTOREV}"

# StarryOS only needs Rust toolchain (defined in kernel.bbclass: rust-native, cargo-native, cargo-binutils-native, llvm-native)
# No need for gmp/libmpc/elfutils/openssl/util-linux - these are not used by StarryOS build system

PV = "${STARRY_VERSION}+git${SRCPV}"

COMPATIBLE_MACHINE = "^(qemuarm64|qemux86-64|qemuriscv64)$"


