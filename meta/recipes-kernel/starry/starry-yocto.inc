SUMMARY = "StarryOS Kernel"
SECTION = "kernel"
LICENSE = "Apache-2.0 & MIT"
HOMEPAGE = "https://github.com/kylin-x-kernel/StarryOS"

LIC_FILES_CHKSUM ?= "file://LICENSE;md5=175792518e4ac015ab6696d16c4f607e \
                    file://arceos/LICENSE;md5=175792518e4ac015ab6696d16c4f607e \
                    file://local_crates/arm-gic/LICENSE;md5=e465e63c18ffff5451890d21f3357cde \
                    file://local_crates/arm-gic/LICENSE-APACHE;md5=3b83ef96387f14655fc854ddc3c6bd57 \
                    file://local_crates/arm-gic/LICENSE-MIT;md5=84e9c9939c771bf128a44e81e28e629e"

UPSTREAM_CHECK_GITTAGREGEX = "(?P<pver>\d+\.\d+(\.\d+)*)"

RECIPE_NO_UPDATE_REASON = "StarryOS kernel recipe managed separately"

STARRY_VERSION_EXTENSION ??= "-starry"

inherit kernel

# StarryOS build system works best in-tree for now
B = "${S}"
# Initialize git submodules before configure
# StarryOS uses git submodules (axplat_crates, etc.) that need to be initialized
do_configure:prepend() {
    cd ${S}
    git submodule update --init --recursive
    
    # axconfig-gen is already installed via cargo install (part of arceos ecosystem)
    # Just ensure ~/.cargo/bin is in PATH
    # Note: axconfig-gen gets auto-installed when running arceos build the first time
}