DEFAULTTUNE ?= "armv8a-softfloat"

TUNEVALID[armv8a] = "Enable instructions for ARMv8-a"
TUNE_CCARGS_MARCH .= "${@bb.utils.contains('TUNE_FEATURES', 'armv8a', ' -march=armv8-a', '', d)}"
MACHINEOVERRIDES =. "${@bb.utils.contains('TUNE_FEATURES', 'armv8a', 'armv8a:', '', d)}"

require conf/machine/include/arm/arch-arm64.inc
require conf/machine/include/arm/feature-arm-softfloat.inc

# Little Endian base configs
AVAILTUNES += "armv8a armv8a-softfloat"
ARMPKGARCH:tune-armv8a                    ?= "armv8a"
ARMPKGARCH:tune-armv8a-softfloat          ?= "armv8a"
TUNE_FEATURES:tune-armv8a                  = "aarch64 armv8a"
TUNE_FEATURES:tune-armv8a-softfloat        = "${TUNE_FEATURES:tune-armv8a} softfloat"
PACKAGE_EXTRA_ARCHS:tune-armv8a            = "aarch64 armv8a"
PACKAGE_EXTRA_ARCHS:tune-armv8a-softfloat  = "${PACKAGE_EXTRA_ARCHS:tune-armv8a} armv8a-softfloat"
BASE_LIB:tune-armv8a                       = "lib64"
BASE_LIB:tune-armv8a-softfloat             = "lib64"

