SUMMARY = "StarryOS Release Image (Minimal for Mass Production)"
LICENSE = "MIT"

# Inherit minimal image
inherit core-image

# Core components (security app and communication drivers)
IMAGE_INSTALL += " packagegroup-starryos-base packagegroup-starryos-secure "

# Production essential tools (OTA upgrade, log collection)
IMAGE_INSTALL += " ota-tools logrotate "

# Remove all non-essential components
IMAGE_INSTALL:remove = " packagegroup-core-tools-debug packagegroup-core-networking bluetooth wifi "

# Kernel configuration (production optimization)
KERNEL_CONFIG_FRAGMENTS += "${LAYERDIR}/recipes-kernel/starryos/11.27/virt-avf.cfg"
KERNEL_CONFIG_FRAGMENTS += "${LAYERDIR}/recipes-kernel/starryos/11.27/secure.cfg"

# Enable CPU performance optimization
EXTRA_OEMAKE_kernel += " CONFIG_CPU_FREQ_DEFAULT_GOV_PERFORMANCE=y "

# Production image optimization
DEBUG_BUILD = "0"
STRIP_MASK = "*"
IMAGE_FSTYPES = "ext4 wic wic.bmap"
IMAGE_ROOTFS_EXTRA_SPACE = "524288"
PARTITION_LAYOUT = "production"

# Disable unnecessary features
MACHINE_FEATURES:remove = " bluetooth wifi qemu-usb audio "

# Dependencies
DEPENDS += "starryos starryos-secure-app ota-tools"
