SUMMARY = "StarryOS Secure Image (Hardened for TEE Scenarios)"
LICENSE = "MIT"

# Inherit minimal image
inherit core-image

# Core components (minimal required)
IMAGE_INSTALL += " packagegroup-starryos-base packagegroup-starryos-secure "

# Security tools (IMA verification, key management)
IMAGE_INSTALL += " ima-evm-utils cryptsetup "

# Remove all debug tools
IMAGE_INSTALL:remove = " packagegroup-core-tools-debug packagegroup-core-networking "

# Kernel configuration (security hardening)
KERNEL_CONFIG_FRAGMENTS += "${LAYERDIR}/recipes-kernel/starryos/11.27/virt-avf.cfg"
KERNEL_CONFIG_FRAGMENTS += "${LAYERDIR}/recipes-kernel/starryos/11.27/secure.cfg"

# Image security hardening
DEBUG_BUILD = "0"
STRIP_MASK = "*"
DISABLE_ROOT_LOGIN = "yes"
IMAGE_FSTYPES = "ext4 wic wic.bmap"
IMAGE_ROOTFS_EXTRA_SPACE = "1048576"

# Image signing (optional, requires vendor tool)
# do_image_complete[prefuncs] += " sign_image"
# sign_image() {
#     ${WORKDIR}/sign-tool ${IMGDEPLOYDIR}/${IMAGE_NAME}.ext4
# }

# Dependencies
DEPENDS += "starryos starryos-secure-app ima-evm-utils"
