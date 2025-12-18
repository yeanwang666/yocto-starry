inherit deploy

# StarryOS uses git for patch management, disable patch.bbclass
PATCHTOOL = "git"

PROVIDES += "virtual/kernel"
# StarryOS uses system Rust/Cargo (via HOSTTOOLS), not Yocto's rust-native
# This avoids the massive dependency chain (python3-native, xz-native, etc.)
DEPENDS = ""
# Disable default deps (virtual/${TARGET_PREFIX}binutils/gcc) as we don't ship cross binutils here
INHIBIT_DEFAULT_DEPS = "1"

# StarryOS kernel doesn't need packaging - only build and deploy
# This prevents package.bbclass from being inherited, avoiding rpm-native dependency
PACKAGES = ""
INHIBIT_PACKAGE_STRIP = "1"
PACKAGE_CLASSES = ""

# Disable all packaging tasks - StarryOS kernel only needs build + deploy
do_package[noexec] = "1"
do_package_setscene[noexec] = "1"
do_packagedata[noexec] = "1"
do_packagedata_setscene[noexec] = "1"
do_package_qa[noexec] = "1"
do_package_qa_setscene[noexec] = "1"
do_package_write_rpm[noexec] = "1"
do_package_write_rpm_setscene[noexec] = "1"
do_populate_sysroot[noexec] = "1"
do_populate_sysroot_setscene[noexec] = "1"

# StarryOS kernel doesn't need fakeroot/pseudo - disable all base.bbclass auto-dependencies
python __anonymous() {
    # Clear all fakeroot/pseudo dependencies added by base.bbclass
    d.delVarFlag('do_prepare_recipe_sysroot', 'depends')
    d.delVarFlag('do_install', 'depends')
    d.delVarFlag('do_install', 'fakeroot')
    d.delVarFlag('do_package', 'depends')
    d.delVarFlag('do_package', 'fakeroot')
    d.delVarFlag('do_package_setscene', 'fakeroot')
    d.delVarFlag('do_package_setscene', 'depends')
    d.delVarFlag('do_devshell', 'fakeroot')
    d.delVarFlag('do_devshell', 'depends')
    
    # Clear patch dependencies (quilt-native, patch-replacement-native)
    # StarryOS uses PATCHTOOL="git" for patch management
    d.delVarFlag('do_patch', 'depends')
    
    # Clear staging.bbclass binutils dependencies
    # StarryOS uses rust-objcopy, not GNU binutils
    d.delVarFlag('do_populate_sysroot', 'depends')
    d.delVarFlag('do_package_qa', 'depends')
    d.delVarFlag('do_package_qa', 'fakeroot')
}

# Default settings
KERNEL_IMAGETYPE ?= "Image"
S = "${WORKDIR}/git"
B = "${S}"

# Export necessary environment variables for make.
# ArceOS uses rust-objcopy from cargo-binutils by default; keep ARCH for platform resolution.
export ARCH = "${@get_starry_arch(d)}"
# rust-objcopy should be available from host's cargo installation
# If not found, the build will install it automatically via cargo
export OBJCOPY = "rust-objcopy --binary-architecture=${ARCH}"

def get_starry_arch(d):
    arch = d.getVar('TARGET_ARCH')
    if arch == 'aarch64':
        return 'aarch64'
    elif arch == 'x86_64':
        return 'x86_64'
    elif arch == 'riscv64':
        return 'riscv64'
    return 'x86_64'

# Allow network access for cargo (temporary solution)
do_compile[network] = "1"

do_configure() {
    # If there is defconfig logic, add it here
    :
}

do_compile() {
    # Ensure tools are in PATH
    # - ~/.cargo/bin: axconfig-gen, rust-objcopy, etc.
    # - /opt/toolchain-musl-aarch64/bin: aarch64-linux-musl-gcc for lwext4
    export PATH="${HOME}/.cargo/bin:/opt/toolchain-musl-aarch64/bin:${PATH}"
    
    # rust-objcopy comes from system HOSTTOOLS (rust-binutils installed via cargo)
    # Verify it's available
    if ! which rust-objcopy > /dev/null 2>&1; then
        bbfatal "rust-objcopy not found. Please install: cargo install cargo-binutils"
    fi
    
    # Verify axconfig-gen is available (required by StarryOS build system)
    if ! which axconfig-gen > /dev/null 2>&1; then
        bbfatal "axconfig-gen not found. Please install: cargo install axconfig-gen"
    fi
    
    # Prevent cargo from updating dependencies (uses existing Cargo.lock)
    # This avoids triggering cyclic dependency errors during git dependency refresh
    export CARGO_NET_OFFLINE=true
    
    # StarryOS build system expects these environment variables (from root Makefile)
    export RUSTC_BOOTSTRAP=1
    export ARCH=aarch64
    export LOG=warn
    export DWARF=y
    export MEMTRACK=n
    export BLK=y
    export NET=y
    export VSOCK=y
    export MEM=1G
    export ICOUNT=n
    export SMP=4
    export A=${S}
    export NO_AXSTD=y
    export AX_LIB=axfeat
    export APP_FEATURES=qemu
    
    # CRITICAL: BitBake HOSTTOOLS isolation requires explicit linker specification
    # - BitBake only exposes 'gcc' in HOSTTOOLS, not the 'cc' symlink
    # - Rust's build.rs scripts default to searching for 'cc' linker
    # - Without these settings, build.rs compilation fails with "linker `cc` not found"
    export RUSTC_LINKER=gcc
    export CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER=gcc
    
    # For bindgen (used by lwext4_rust and other crates with C bindings)
    # Set libclang path so bindgen can find it
    export LIBCLANG_PATH=/usr/lib/llvm-19/lib
    
    # Build StarryOS kernel
    cd ${S}
    make -C arceos build
}

# StarryOS kernel: skip do_install, only use do_deploy
# This avoids triggering package.bbclass and its dependencies (rpm-native, etc.)
do_install[noexec] = "1"

do_deploy() {
    install -d ${DEPLOYDIR}
    
    # Find the actual kernel binary and ELF files
    # StarryOS build names them as ${APP_NAME}_${ARCH}-${PLATFORM}.{bin,elf}
    # where APP_NAME is derived from the parent directory name
    KERNEL_BIN=$(find ${S} -maxdepth 1 -name "*_aarch64-qemu-virt.bin" | head -1)
    KERNEL_ELF=$(find ${S} -maxdepth 1 -name "*_aarch64-qemu-virt.elf" | head -1)
    
    if [ -n "$KERNEL_BIN" ]; then
        bbnote "Deploying kernel binary: $KERNEL_BIN"
        install -m 0644 "$KERNEL_BIN" ${DEPLOYDIR}/${KERNEL_IMAGETYPE}
    else
        bbwarn "No kernel binary found in ${S}"
    fi
    
    if [ -n "$KERNEL_ELF" ]; then
        bbnote "Deploying kernel ELF: $KERNEL_ELF"
        install -m 0644 "$KERNEL_ELF" ${DEPLOYDIR}/${KERNEL_IMAGETYPE}.elf
    else
        bbwarn "No kernel ELF found in ${S}"
    fi
}
addtask deploy after do_compile before do_build

# Disable unnecessary tasks
do_compile_kernelmodules[noexec] = "1"
do_shared_workdir[noexec] = "1"
do_strip[noexec] = "1"
