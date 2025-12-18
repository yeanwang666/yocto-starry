# Software floating point support for ARM 
# Used by StarryOS which targets aarch64-unknown-none-softfloat

TUNEVALID[softfloat] = "Use software floating point "

# Disable FP/NEON/SIMD registers in generated code
# This matches StarryOS arceos/scripts/make/build_c.mk settings
TUNE_CCARGS .= "${@bb.utils.contains('TUNE_FEATURES', 'softfloat', ' -mgeneral-regs-only', '', d)}"
