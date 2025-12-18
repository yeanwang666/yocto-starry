MACHINE_FEATURES = "screen ext4"

MACHINEOVERRIDES =. "qemuall:"

IMAGE_FSTYPES += "tar.bz2 ext4"

# Don't include kernels in standard images
RDEPENDS:${KERNEL_PACKAGE_NAME}-base = ""

# Use a common kernel recipe for all QEMU machines
PREFERRED_PROVIDER_virtual/kernel ??= "starry-yoctol"

EXTRA_IMAGEDEPENDS += "qemu-system-native"

IMAGE_CLASSES += "qemuboot"
