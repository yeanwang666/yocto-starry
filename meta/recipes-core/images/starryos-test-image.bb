SUMMARY = "StarryOS Test Image (with Debug Tools for Development)"
LICENSE = "MIT"

# Inherit base image
inherit core-image

# Core components
IMAGE_INSTALL += " packagegroup-starryos-base packagegroup-starryos-secure "

# Debug tools
IMAGE_INSTALL += " gdb perf strace lsof dmesg socat "

# Hardware testing tools (optional)
IMAGE_INSTALL += " i2c-tools gpio-tools "

# Kernel configuration
KERNEL_CONFIG_FRAGMENTS += "${LAYERDIR}/recipes-kernel/starryos/11.27/virt-avf.cfg"

# Enable kernel debug symbols for gdb
EXTRA_OEMAKE_kernel += " CONFIG_DEBUG_INFO=y CONFIG_PRINTK=y "

# Image configuration (read-write, keep debug info)
IMAGE_FSTYPES = "ext4 wic wic.bmap"
DEBUG_BUILD = "1"
STRIP_MASK = ""
IMAGE_ROOTFS_EXTRA_SPACE = "2097152"

# Dependencies
DEPENDS += "packagegroup-starryos"
